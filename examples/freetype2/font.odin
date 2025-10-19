package font

import "core:log"
import "core:math"
import "vendor:stb/image"
import "core:strings"

CHARACTER :: struct {
    width, height : u32,
    bearing_x, bearing_y : i32,
    advance : long,
    u,v,uv_width, uv_height : f32,
}

pixel  :: [4]u8
pixels :: []pixel

ATLAS :: struct {
    width, height, size : u32,
    data : pixels,
}

CONTEXT :: struct {
    lib : Library,
    face : Face,
    atlas : ATLAS,
    char_info : map[rune]CHARACTER
}

init :: proc (cxt : ^CONTEXT, atlas_width, atlas_height : u32) {

    // Init freetype
    err := Init_FreeType(&cxt.lib)
    if err != .Ok {
        log.error("Failed to init freetype", err)
    } else {
        log.info("Loading Freetype2...")
    }

    err = New_Face(cxt.lib, cstring("freetype2/Roboto-Regular.ttf"),0, &cxt.face)
    if err == .Unknown_File_Format {
        log.error("Failed to Recognize the file format", err)
    } else if err != .Ok{
        log.error("Failed to Create new freetype face", err)
    } else {
        log.info("Creating font face...", err)
    }

    err = Set_Pixel_Sizes(cxt.face, 0, 32)
    if err != .Ok {
        log.error("Failed to set pixel size", err)
    } else {
        log.info("pixel size set")
    }

    cxt.atlas.width, cxt.atlas.height = atlas_width, atlas_height
    cxt.atlas.size = cxt.atlas.width * cxt.atlas.height * 4

    // create atlas
    WIDTH, HEIGHT : u32 = cxt.atlas.width, cxt.atlas.height
    cxt.atlas.data = make([]pixel, WIDTH * HEIGHT)
    w_offset, h_offset, max_height : u32

    for i:=' '; i < 127; i+=1 {
        glyph_slot := get_glyph_slot(cxt.face, i)

        err = Load_Char(cxt.face, u32(i), .RENDER )
        if err != .Ok {
            log.error("Failed to load rune", i)
        }

        err = Render_Glyph(cxt.face.glyph, .NORMAL )
        if err != .Ok {
            log.error("Failed to render glyph for rune", i)
        }

        if glyph_slot.bitmap.pixel_mode != PIXEL_MODE_GRAY  ||
            glyph_slot.bitmap.num_grays != 256 {
                log.error("Unsupported pixel format!!",
                          glyph_slot.bitmap.pixel_mode,
                          glyph_slot.bitmap.num_grays)
        }

        width := u32(glyph_slot.bitmap.width)
        height := u32(glyph_slot.bitmap.rows)
        buffer_size := u32(width * height * 4)

        if u32(height) > max_height {
            max_height = height
        }

        src : [^]u8 = glyph_slot.bitmap.buffer
        start_of_line := 0
        dst :u32= 0

        if w_offset + width > WIDTH {
            h_offset = h_offset + max_height
            w_offset = 0
        }

        // TODO: fetch character info
        cxt.char_info[rune(i)] = CHARACTER {
            width, height,
            glyph_slot.bitmap_left,
            glyph_slot.bitmap_top,
            glyph_slot.advance.x,
            f32(w_offset) / f32(WIDTH),
            f32(h_offset) / f32(HEIGHT),
            f32(width) / f32(WIDTH),
            f32(height) / f32(HEIGHT),
        }

        for y:u32=0;y < height; y +=1 {
            for x:u32=0; x < width; x+=1 {
                pos := x + y * WIDTH + w_offset + (h_offset * WIDTH)
                cxt.atlas.data[pos].rgb = 0xff
                cxt.atlas.data[pos].a = src[x + y * width]
            }
        }

        w_offset = w_offset + width
        if w_offset > WIDTH {
            h_offset = h_offset + max_height
            w_offset = 0
        }
    }

    when ODIN_DEBUG {
        image.write_png("atlas.png", i32(WIDTH), i32(HEIGHT), 4, &cxt.atlas.data[0],i32(WIDTH * 4))
    }
}

get_glyph_slot :: proc(face : Face, r : rune) -> GlyphSlot {
    err := Load_Char(face, u32(r), .RENDER)
    if err != .Ok {
        log.error("Failed to load rune", r)
    }

    err = Render_Glyph(face.glyph, .NORMAL)
    if err != .Ok {
        log.error("Failed to render glyph for rune", r)
    }

    return face.glyph
}
