// Thin C11 PDFium bridge for Hoofy Reader (Linux / macOS / Windows).
#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif

#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <math.h>

#include "fpdfview.h"
#include "fpdf_doc.h"
#include "fpdf_text.h"
#include "fpdf_annot.h"
#include "fpdf_save.h"

static FILE *hoofy_fopen_utf8_wb(const char *utf8_path) {
    if (!utf8_path || !*utf8_path) return NULL;
#ifdef _WIN32
    int wlen = MultiByteToWideChar(CP_UTF8, 0, utf8_path, -1, NULL, 0);
    if (wlen <= 0) return NULL;
    wchar_t *wpath = (wchar_t *)malloc((size_t)wlen * sizeof(wchar_t));
    if (!wpath) return NULL;
    if (MultiByteToWideChar(CP_UTF8, 0, utf8_path, -1, wpath, wlen) <= 0) {
        free(wpath);
        return NULL;
    }
    FILE *fp = _wfopen(wpath, L"wb");
    free(wpath);
    return fp;
#else
    return fopen(utf8_path, "wb");
#endif
}

typedef struct {
    FPDF_DOCUMENT doc;
    uint8_t *owned_buf;
} HoofyPdfHandle;

typedef struct {
    uint32_t start_char;
    uint32_t end_char;
    uint32_t text_off;
    uint32_t text_len;
    float x;
    float y;
    float w;
    float h;
} HoofyPdfTextLine;

typedef struct {
    uint32_t page_index;
    uint32_t level;
    uint32_t title_off;
    uint32_t title_len;
} HoofyPdfTocItem;

static int g_pdfium_inited = 0;

static void hoofy_pdf_ensure_init(void) {
    if (!g_pdfium_inited) {
        FPDF_LIBRARY_CONFIG cfg;
        memset(&cfg, 0, sizeof(cfg));
        cfg.version = 2;
        FPDF_InitLibraryWithConfig(&cfg);
        g_pdfium_inited = 1;
    }
}

static size_t utf16le_to_utf8(const uint16_t *src, size_t units, uint8_t *dst, size_t cap) {
    size_t out = 0;
    for (size_t i = 0; i < units; i++) {
        uint32_t cp = src[i];
        if (cp == 0) break;
        if (cp >= 0xD800u && cp <= 0xDBFFu && i + 1 < units) {
            uint32_t lo = src[i + 1];
            if (lo >= 0xDC00u && lo <= 0xDFFFu) {
                cp = 0x10000u + (((cp - 0xD800u) << 10) | (lo - 0xDC00u));
                i++;
            }
        }
        if (cp <= 0x7Fu) {
            if (out + 1 > cap) break;
            dst[out++] = (uint8_t)cp;
        } else if (cp <= 0x7FFu) {
            if (out + 2 > cap) break;
            dst[out++] = (uint8_t)(0xC0u | (cp >> 6));
            dst[out++] = (uint8_t)(0x80u | (cp & 0x3Fu));
        } else if (cp <= 0xFFFFu) {
            if (out + 3 > cap) break;
            dst[out++] = (uint8_t)(0xE0u | (cp >> 12));
            dst[out++] = (uint8_t)(0x80u | ((cp >> 6) & 0x3Fu));
            dst[out++] = (uint8_t)(0x80u | (cp & 0x3Fu));
        } else if (cp <= 0x10FFFFu) {
            if (out + 4 > cap) break;
            dst[out++] = (uint8_t)(0xF0u | (cp >> 18));
            dst[out++] = (uint8_t)(0x80u | ((cp >> 12) & 0x3Fu));
            dst[out++] = (uint8_t)(0x80u | ((cp >> 6) & 0x3Fu));
            dst[out++] = (uint8_t)(0x80u | (cp & 0x3Fu));
        }
    }
    return out;
}

uint64_t hoofy_pdf_open_file(const uint8_t *path, size_t path_len) {
    if (!path || path_len == 0) return 0;
    hoofy_pdf_ensure_init();
    char *cpath = (char *)malloc(path_len + 1);
    if (!cpath) return 0;
    memcpy(cpath, path, path_len);
    cpath[path_len] = '\0';

    FPDF_DOCUMENT doc = FPDF_LoadDocument(cpath, NULL);
    free(cpath);
    if (!doc) return 0;

    HoofyPdfHandle *h = (HoofyPdfHandle *)calloc(1, sizeof(HoofyPdfHandle));
    if (!h) {
        FPDF_CloseDocument(doc);
        return 0;
    }
    h->doc = doc;
    return (uint64_t)(uintptr_t)h;
}

uint64_t hoofy_pdf_open_mem(const uint8_t *data, size_t data_len) {
    if (!data || data_len == 0) return 0;
    hoofy_pdf_ensure_init();

    uint8_t *copy = (uint8_t *)malloc(data_len);
    if (!copy) return 0;
    memcpy(copy, data, data_len);

    FPDF_DOCUMENT doc = FPDF_LoadMemDocument(copy, (int)data_len, NULL);
    if (!doc) {
        free(copy);
        return 0;
    }

    HoofyPdfHandle *h = (HoofyPdfHandle *)calloc(1, sizeof(HoofyPdfHandle));
    if (!h) {
        FPDF_CloseDocument(doc);
        free(copy);
        return 0;
    }
    h->doc = doc;
    h->owned_buf = copy;
    return (uint64_t)(uintptr_t)h;
}

void hoofy_pdf_close(uint64_t handle) {
    if (!handle) return;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    if (h->doc) FPDF_CloseDocument(h->doc);
    if (h->owned_buf) free(h->owned_buf);
    free(h);
}

uint32_t hoofy_pdf_page_count(uint64_t handle) {
    if (!handle) return 0;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    int n = FPDF_GetPageCount(h->doc);
    return n > 0 ? (uint32_t)n : 0u;
}

size_t hoofy_pdf_get_meta(
    uint64_t handle,
    const uint8_t *tag,
    size_t tag_len,
    uint8_t *out,
    size_t out_cap
) {
    if (!handle || !tag || tag_len == 0 || !out || out_cap == 0) return 0;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    char ctag[64];
    if (tag_len >= sizeof(ctag)) return 0;
    memcpy(ctag, tag, tag_len);
    ctag[tag_len] = '\0';

    unsigned long needed = FPDF_GetMetaText(h->doc, ctag, NULL, 0);
    if (needed <= 2) return 0;
    uint16_t *u16 = (uint16_t *)malloc(needed);
    if (!u16) return 0;
    unsigned long got = FPDF_GetMetaText(h->doc, ctag, u16, needed);
    size_t written = utf16le_to_utf8(u16, got / 2, out, out_cap);
    free(u16);
    return written;
}

int32_t hoofy_pdf_page_size(uint64_t handle, uint32_t page_index, float *out_w, float *out_h) {
    if (!handle || !out_w || !out_h) return 0;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    FS_SIZEF sz;
    if (!FPDF_GetPageSizeByIndexF(h->doc, (int)page_index, &sz)) return 0;
    *out_w = sz.width;
    *out_h = sz.height;
    return 1;
}

int32_t hoofy_pdf_render_rgba(
    uint64_t handle,
    uint32_t page_index,
    uint32_t width,
    uint32_t height,
    uint32_t dark_ink,
    uint8_t *out_rgba,
    size_t out_len
) {
    if (!handle || width == 0 || height == 0 || !out_rgba) return 0;
    size_t expected = (size_t)width * (size_t)height * 4u;
    if (out_len < expected) return 0;

    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    FPDF_PAGE page = FPDF_LoadPage(h->doc, (int)page_index);
    if (!page) return 0;

    FPDF_BITMAP bmp = FPDFBitmap_Create((int)width, (int)height, 1);
    if (!bmp) {
        FPDF_ClosePage(page);
        return 0;
    }

    // Fill warm archival paper white (0xFFFCFAF5 in ARGB) before vector rasterization.
    FPDFBitmap_FillRect(bmp, 0, 0, (int)width, (int)height, 0xFFFCFAF5u);
    FPDF_RenderPageBitmap(bmp, page, 0, 0, (int)width, (int)height, 0, FPDF_ANNOT | FPDF_LCD_TEXT);

    const uint8_t *src = (const uint8_t *)FPDFBitmap_GetBuffer(bmp);
    int stride = FPDFBitmap_GetStride(bmp);
    for (uint32_t y = 0; y < height; y++) {
        const uint8_t *row = src + (size_t)y * (size_t)stride;
        uint8_t *dst = out_rgba + (size_t)y * (size_t)width * 4u;
        for (uint32_t x = 0; x < width; x++) {
            uint8_t b = row[x * 4 + 0];
            uint8_t g = row[x * 4 + 1];
            uint8_t r = row[x * 4 + 2];
            uint8_t a = row[x * 4 + 3];
            if (dark_ink) {
                // Soft warm luminance inversion for comfortable night PDF study
                r = (uint8_t)(255u - r);
                g = (uint8_t)(255u - g);
                b = (uint8_t)(255u - b);
                r = (uint8_t)((r * 232u) / 255u + 16u);
                g = (uint8_t)((g * 228u) / 255u + 15u);
                b = (uint8_t)((b * 220u) / 255u + 14u);
            }
            dst[x * 4 + 0] = r;
            dst[x * 4 + 1] = g;
            dst[x * 4 + 2] = b;
            dst[x * 4 + 3] = a;
        }
    }

    FPDFBitmap_Destroy(bmp);
    FPDF_ClosePage(page);
    return 1;
}

static float clamp01(float v) {
    if (v < 0.0f) return 0.0f;
    if (v > 1.0f) return 1.0f;
    return v;
}

uint32_t hoofy_pdf_extract_text_lines(
    uint64_t handle,
    uint32_t page_index,
    HoofyPdfTextLine *out_lines,
    size_t max_lines,
    uint8_t *text_buf,
    size_t text_cap,
    uint32_t *out_text_len
) {
    if (out_text_len) *out_text_len = 0;
    if (!handle || !out_lines || max_lines == 0 || !text_buf || text_cap == 0) return 0;

    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    FPDF_PAGE page = FPDF_LoadPage(h->doc, (int)page_index);
    if (!page) return 0;

    double pw = FPDF_GetPageWidth(page);
    double ph = FPDF_GetPageHeight(page);
    if (pw <= 0.0 || ph <= 0.0) {
        FPDF_ClosePage(page);
        return 0;
    }

    FPDF_TEXTPAGE tp = FPDFText_LoadPage(page);
    if (!tp) {
        FPDF_ClosePage(page);
        return 0;
    }

    int count = FPDFText_CountChars(tp);
    uint32_t line_count = 0;
    size_t text_pos = 0;

    int in_line = 0;
    uint32_t cur_start = 0;
    uint32_t cur_end = 0;
    uint32_t cur_text_off = 0;
    double min_l = 0.0, max_r = 0.0, min_b = 0.0, max_t = 0.0;
    double prev_y_mid = 0.0;

    for (int i = 0; i <= count; i++) {
        uint32_t ch = (i < count) ? FPDFText_GetUnicode(tp, i) : 10u;
        double l = 0, r = 0, b = 0, t = 0;
        int has_box = 0;
        if (i < count && ch >= 32u) {
            has_box = FPDFText_GetCharBox(tp, i, &l, &r, &b, &t) && (r > l || t > b);
        }

        int line_break = (i == count) || (ch == 10u) || (ch == 13u);
        if (!line_break && in_line && has_box) {
            double y_mid = 0.5 * (b + t);
            double line_h = (max_t - min_b);
            if (line_h < 6.0) line_h = 10.0;
            if (fabs(y_mid - prev_y_mid) > line_h * 0.75) {
                line_break = 1;
            }
        }

        if (line_break && in_line) {
            if (line_count < max_lines && text_pos > cur_text_off) {
                float nx = clamp01((float)(min_l / pw));
                float ny = clamp01((float)((ph - max_t) / ph));
                float nw = clamp01((float)((max_r - min_l) / pw));
                float nh = clamp01((float)((max_t - min_b) / ph));
                out_lines[line_count].start_char = cur_start;
                out_lines[line_count].end_char = cur_end;
                out_lines[line_count].text_off = cur_text_off;
                out_lines[line_count].text_len = (uint32_t)(text_pos - cur_text_off);
                out_lines[line_count].x = nx;
                out_lines[line_count].y = ny;
                out_lines[line_count].w = nw;
                out_lines[line_count].h = nh;
                line_count++;
            }
            in_line = 0;
        }

        if (i < count && ch >= 32u) {
            if (!in_line) {
                if (!has_box && ch == 32u) continue;
                in_line = 1;
                cur_start = (uint32_t)i;
                cur_end = (uint32_t)(i + 1);
                cur_text_off = (uint32_t)text_pos;
                if (has_box) {
                    min_l = l; max_r = r; min_b = b; max_t = t;
                    prev_y_mid = 0.5 * (b + t);
                } else {
                    min_l = 0; max_r = 0; min_b = 0; max_t = 0;
                    prev_y_mid = 0;
                }
            } else {
                cur_end = (uint32_t)(i + 1);
                if (has_box) {
                    if (max_r <= min_l) {
                        min_l = l; max_r = r; min_b = b; max_t = t;
                    } else {
                        if (l < min_l) min_l = l;
                        if (r > max_r) max_r = r;
                        if (b < min_b) min_b = b;
                        if (t > max_t) max_t = t;
                    }
                    prev_y_mid = 0.5 * (b + t);
                }
            }
            uint16_t u16 = (uint16_t)(ch & 0xFFFFu);
            text_pos += utf16le_to_utf8(&u16, 1, text_buf + text_pos, text_cap - text_pos);
        }
    }

    if (out_text_len) *out_text_len = (uint32_t)text_pos;
    FPDFText_ClosePage(tp);
    FPDF_ClosePage(page);
    return line_count;
}

static void walk_bookmarks(
    FPDF_DOCUMENT doc,
    FPDF_BOOKMARK bm,
    uint32_t level,
    HoofyPdfTocItem *out_items,
    size_t max_items,
    uint32_t *count,
    uint8_t *title_buf,
    size_t title_cap,
    size_t *title_pos
) {
    while (bm && *count < max_items) {
        unsigned long needed = FPDFBookmark_GetTitle(bm, NULL, 0);
        size_t start_off = *title_pos;
        if (needed > 2) {
            uint16_t *u16 = (uint16_t *)malloc(needed);
            if (u16) {
                unsigned long got = FPDFBookmark_GetTitle(bm, u16, needed);
                *title_pos += utf16le_to_utf8(u16, got / 2, title_buf + *title_pos, title_cap - *title_pos);
                free(u16);
            }
        }
        FPDF_DEST dest = FPDFBookmark_GetDest(doc, bm);
        int pg = dest ? FPDFDest_GetDestPageIndex(doc, dest) : 0;
        if (pg < 0) pg = 0;

        if (*title_pos > start_off) {
            uint32_t idx = *count;
            out_items[idx].page_index = (uint32_t)pg;
            out_items[idx].level = level;
            out_items[idx].title_off = (uint32_t)start_off;
            out_items[idx].title_len = (uint32_t)(*title_pos - start_off);
            *count = idx + 1;
        }

        if (level < 2u) {
            FPDF_BOOKMARK child = FPDFBookmark_GetFirstChild(doc, bm);
            if (child) {
                walk_bookmarks(doc, child, level + 1u, out_items, max_items, count, title_buf, title_cap, title_pos);
            }
        }
        bm = FPDFBookmark_GetNextSibling(doc, bm);
    }
}

uint32_t hoofy_pdf_extract_toc(
    uint64_t handle,
    HoofyPdfTocItem *out_items,
    size_t max_items,
    uint8_t *title_buf,
    size_t title_cap,
    uint32_t *out_title_len
) {
    if (out_title_len) *out_title_len = 0;
    if (!handle || !out_items || max_items == 0 || !title_buf || title_cap == 0) return 0;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;

    uint32_t count = 0;
    size_t pos = 0;
    FPDF_BOOKMARK root = FPDFBookmark_GetFirstChild(h->doc, NULL);
    walk_bookmarks(h->doc, root, 0u, out_items, max_items, &count, title_buf, title_cap, &pos);
    if (out_title_len) *out_title_len = (uint32_t)pos;
    return count;
}

typedef struct {
    FPDF_FILEWRITE base;
    FILE *fp;
    int error;
} HoofyFileWrite;

static int hoofy_pdf_write_block(struct FPDF_FILEWRITE_ *self, const void *data, unsigned long size) {
    HoofyFileWrite *fw = (HoofyFileWrite *)self;
    if (!fw || !fw->fp || fw->error) return 0;
    if (size == 0) return 1;
    if (fwrite(data, 1, (size_t)size, fw->fp) != (size_t)size) {
        fw->error = 1;
        return 0;
    }
    return 1;
}

static FPDF_WCHAR *utf8_to_utf16le_alloc(const uint8_t *src, size_t len) {
    if (!src || len == 0) return NULL;
    // At most len UTF-16 code units + 1 NUL terminator (4 UTF-8 bytes -> 2 UTF-16 units).
    size_t cap = len + 1u;
    FPDF_WCHAR *out = (FPDF_WCHAR *)malloc(cap * sizeof(FPDF_WCHAR));
    if (!out) return NULL;

    size_t pos = 0;
    size_t i = 0;
    while (i < len) {
        uint8_t b0 = src[i];
        uint32_t cp = 0xFFFDu;
        if (b0 < 0x80u) {
            cp = b0;
            i += 1u;
        } else if ((b0 & 0xE0u) == 0xC0u && i + 1u < len && (src[i + 1u] & 0xC0u) == 0x80u) {
            cp = ((uint32_t)(b0 & 0x1Fu) << 6) | (uint32_t)(src[i + 1u] & 0x3Fu);
            if (cp < 0x80u) cp = 0xFFFDu;
            i += 2u;
        } else if ((b0 & 0xF0u) == 0xE0u && i + 2u < len &&
                   (src[i + 1u] & 0xC0u) == 0x80u && (src[i + 2u] & 0xC0u) == 0x80u) {
            cp = ((uint32_t)(b0 & 0x0Fu) << 12) |
                 ((uint32_t)(src[i + 1u] & 0x3Fu) << 6) |
                 (uint32_t)(src[i + 2u] & 0x3Fu);
            if (cp < 0x800u || (cp >= 0xD800u && cp <= 0xDFFFu)) cp = 0xFFFDu;
            i += 3u;
        } else if ((b0 & 0xF8u) == 0xF0u && i + 3u < len &&
                   (src[i + 1u] & 0xC0u) == 0x80u &&
                   (src[i + 2u] & 0xC0u) == 0x80u &&
                   (src[i + 3u] & 0xC0u) == 0x80u) {
            cp = ((uint32_t)(b0 & 0x07u) << 18) |
                 ((uint32_t)(src[i + 1u] & 0x3Fu) << 12) |
                 ((uint32_t)(src[i + 2u] & 0x3Fu) << 6) |
                 (uint32_t)(src[i + 3u] & 0x3Fu);
            if (cp < 0x10000u || cp > 0x10FFFFu) cp = 0xFFFDu;
            i += 4u;
        } else {
            i += 1u;
        }

        if (cp <= 0xFFFFu) {
            out[pos++] = (FPDF_WCHAR)cp;
        } else {
            cp -= 0x10000u;
            out[pos++] = (FPDF_WCHAR)(0xD800u + (cp >> 10));
            out[pos++] = (FPDF_WCHAR)(0xDC00u + (cp & 0x3FFu));
        }
    }
    out[pos] = 0u;
    return out;
}

static int32_t set_annot_contents(FPDF_ANNOTATION annot, const uint8_t *contents_utf8, size_t contents_len) {
    if (!contents_utf8 || contents_len == 0) return 1;
    FPDF_WCHAR *u16 = utf8_to_utf16le_alloc(contents_utf8, contents_len);
    if (!u16) return 0;
    FPDF_BOOL ok = FPDFAnnot_SetStringValue(annot, "Contents", u16);
    free(u16);
    return ok ? 1 : 0;
}

int32_t hoofy_pdf_add_highlight_annot(
    uint64_t handle,
    uint32_t page_index,
    float nx,
    float ny,
    float nw,
    float nh,
    uint8_t r,
    uint8_t g,
    uint8_t b,
    uint8_t a,
    const uint8_t *contents_utf8,
    size_t contents_len
) {
    if (!handle) return 0;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    FPDF_PAGE page = FPDF_LoadPage(h->doc, (int)page_index);
    if (!page) return 0;

    double pw = FPDF_GetPageWidth(page);
    double ph = FPDF_GetPageHeight(page);
    if (pw <= 0.0 || ph <= 0.0) {
        FPDF_ClosePage(page);
        return 0;
    }

    float cx = clamp01(nx);
    float cy = clamp01(ny);
    float cw = clamp01(nw);
    float ch = clamp01(nh);
    if (cx + cw > 1.0f) cw = 1.0f - cx;
    if (cy + ch > 1.0f) ch = 1.0f - cy;
    if (cw <= 0.0f || ch <= 0.0f) {
        FPDF_ClosePage(page);
        return 0;
    }

    float left = cx * (float)pw;
    float right = (cx + cw) * (float)pw;
    float top = (1.0f - cy) * (float)ph;
    float bottom = (1.0f - (cy + ch)) * (float)ph;

    FPDF_ANNOTATION annot = FPDFPage_CreateAnnot(page, FPDF_ANNOT_HIGHLIGHT);
    if (!annot) {
        FPDF_ClosePage(page);
        return 0;
    }

    FS_RECTF rect;
    rect.left = left;
    rect.top = top;
    rect.right = right;
    rect.bottom = bottom;

    FS_QUADPOINTSF qp;
    qp.x1 = left;  qp.y1 = top;
    qp.x2 = right; qp.y2 = top;
    qp.x3 = left;  qp.y3 = bottom;
    qp.x4 = right; qp.y4 = bottom;

    int32_t ok = 1;
    if (!FPDFAnnot_SetRect(annot, &rect)) ok = 0;
    if (ok && !FPDFAnnot_AppendAttachmentPoints(annot, &qp)) ok = 0;
    if (ok && !FPDFAnnot_SetColor(annot, FPDFANNOT_COLORTYPE_Color, (unsigned int)r, (unsigned int)g, (unsigned int)b, (unsigned int)a)) ok = 0;
    if (ok) {
        (void)FPDFAnnot_SetFlags(annot, FPDF_ANNOT_FLAG_PRINT);
        if (!set_annot_contents(annot, contents_utf8, contents_len)) ok = 0;
    }

    FPDFPage_CloseAnnot(annot);
    FPDF_ClosePage(page);
    return ok;
}

int32_t hoofy_pdf_add_text_note_annot(
    uint64_t handle,
    uint32_t page_index,
    float nx,
    float ny,
    uint8_t r,
    uint8_t g,
    uint8_t b,
    const uint8_t *contents_utf8,
    size_t contents_len
) {
    if (!handle) return 0;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    FPDF_PAGE page = FPDF_LoadPage(h->doc, (int)page_index);
    if (!page) return 0;

    double pw = FPDF_GetPageWidth(page);
    double ph = FPDF_GetPageHeight(page);
    if (pw <= 0.0 || ph <= 0.0) {
        FPDF_ClosePage(page);
        return 0;
    }

    float left = clamp01(nx) * (float)pw;
    float top = (1.0f - clamp01(ny)) * (float)ph;
    float right = left + 20.0f;
    float bottom = top - 20.0f;
    if (right > (float)pw) {
        right = (float)pw;
        left = right - 20.0f;
        if (left < 0.0f) left = 0.0f;
    }
    if (bottom < 0.0f) {
        bottom = 0.0f;
        top = bottom + 20.0f;
        if (top > (float)ph) top = (float)ph;
    }

    FPDF_ANNOTATION annot = FPDFPage_CreateAnnot(page, FPDF_ANNOT_TEXT);
    if (!annot) {
        FPDF_ClosePage(page);
        return 0;
    }

    FS_RECTF rect;
    rect.left = left;
    rect.top = top;
    rect.right = right;
    rect.bottom = bottom;

    int32_t ok = 1;
    if (!FPDFAnnot_SetRect(annot, &rect)) ok = 0;
    if (ok && !FPDFAnnot_SetColor(annot, FPDFANNOT_COLORTYPE_Color, (unsigned int)r, (unsigned int)g, (unsigned int)b, 255u)) ok = 0;
    if (ok) {
        (void)FPDFAnnot_SetFlags(annot, FPDF_ANNOT_FLAG_PRINT);
        if (!set_annot_contents(annot, contents_utf8, contents_len)) ok = 0;
    }

    FPDFPage_CloseAnnot(annot);
    FPDF_ClosePage(page);
    return ok;
}

int32_t hoofy_pdf_save_copy(uint64_t handle, const uint8_t *out_path, size_t out_path_len) {
    if (!handle || !out_path || out_path_len == 0) return 0;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;

    char *cpath = (char *)malloc(out_path_len + 1u);
    if (!cpath) return 0;
    memcpy(cpath, out_path, out_path_len);
    cpath[out_path_len] = '\0';

    FILE *fp = hoofy_fopen_utf8_wb(cpath);
    free(cpath);
    if (!fp) return 0;

    HoofyFileWrite fw;
    memset(&fw, 0, sizeof(fw));
    fw.base.version = 1;
    fw.base.WriteBlock = hoofy_pdf_write_block;
    fw.fp = fp;
    fw.error = 0;

    FPDF_BOOL saved = FPDF_SaveAsCopy(h->doc, &fw.base, FPDF_NO_INCREMENTAL);
    int close_rc = fclose(fp);
    return (saved && !fw.error && close_rc == 0) ? 1 : 0;
}

uint32_t hoofy_pdf_annot_count(uint64_t handle, uint32_t page_index) {
    if (!handle) return 0u;
    HoofyPdfHandle *h = (HoofyPdfHandle *)(uintptr_t)handle;
    FPDF_PAGE page = FPDF_LoadPage(h->doc, (int)page_index);
    if (!page) return 0u;
    int count = FPDFPage_GetAnnotCount(page);
    FPDF_ClosePage(page);
    return count > 0 ? (uint32_t)count : 0u;
}
