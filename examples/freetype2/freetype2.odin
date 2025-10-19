package font

import "core:c"

long :: c.long
ulong :: c.ulong

Pos :: long
Fixed :: long

Bool :: u8

Handle  :: rawptr

FT_Library :: struct {}
// pre-processors were used for defining Face_Interval.
// So defining it as an opaque struct
Face_Internal :: struct {}

Library :: ^FT_Library
Face :: ^FaceRec
GlyphSlot :: ^GlyphSlotRec

CharMap :: ^CharMapRec
Size :: ^SizeRec
Module :: ^ModuleRec
ListNode :: ^ListNodeRec
Stream :: ^StreamRec
Driver_Class :: ^Driver_ClassRec
Driver :: ^DriverRec

PIXEL_MODE_GRAY :: 2

when ODIN_OS == .Linux {
    foreign import libfreetype "libfreetype.a"
}

@(default_calling_convention = "c")
@(link_prefix = "FT_")
foreign libfreetype {
    Init_FreeType :: proc(library : ^Library) -> Error ---;
    New_Face :: proc( library : Library, filepathname : cstring,
                      face_index : long,
                      face : ^Face ) -> Error ---;
    Set_Pixel_Sizes :: proc(face : Face,
                            pixel_width,pixel_height : uint ) -> Error ---;
    Load_Char :: proc(face : Face, char_code : u32,
                      load_flags : LOAD_FLAG ) -> Error ---;
    Render_Glyph :: proc( slot : GlyphSlot,
                         render_mode : Render_Mode ) -> Error ---;
}

Vector :: struct { x, y : Pos }

LOAD_FLAG :: enum i32 {
    DEFAULT                      = 0x0,
    NO_SCALE                     = 1 << 0,
    NO_HINTING                   = 1 << 1,
    RENDER                       = 1 << 2,
    NO_BITMAP                    = 1 << 3,
    VERTICAL_LAYOUT              = 1 << 4,
    FORCE_AUTOHINT               = 1 << 5,
    CROP_BITMAP                  = 1 << 6,
    PEDANTIC                     = 1 << 7,
    IGNORE_GLOBAL_ADVANCE_WIDTH  = 1 << 9,
    NO_RECURSE                   = 1 << 10,
    IGNORE_TRANSFORM             = 1 << 11,
    MONOCHROME                   = 1 << 12,
    LINEAR_DESIGN                = 1 << 13,
    SBITS_ONLY                   = 1 << 14,
    NO_AUTOHINT                  = 1 << 15,
    /* Bits 16-19 are used by `FT_LOAD_TARGET_` */
    COLOR                        = 1 << 20,
    COMPUTE_METRICS              = 1 << 21,
    BITMAP_METRICS_ONLY          = 1 << 22,
}

Generic :: struct {
    data : rawptr,
    finalizer : proc "c" ( object : rawptr )
}

Glyph_Metrics :: struct {
    width,
    height,

    horiBearingX,
    horiBearingY,
    horiAdvance,

    vertBearingX,
    vertBearingY,
    vertAdvance : Pos
}

Glyph_Format :: enum i32
{
    NONE = 0,
    COMPOSITE = 'c'<<24 | 'o'<<16 | 'm'<<8 | 'p'<<0,
    BITMAP    = 'b'<<24 | 'i'<<16 | 't'<<8 | 's'<<0,
    OUTLINE   = 'o'<<24 | 'u'<<16 | 't'<<8 | 'l'<<0,
    PLOTTER   = 'p'<<24 | 'l'<<16 | 'o'<<8 | 't'<<0,
    SVG       = 'S'<<24 | 'V'<<16 | 'G'<<8 | ' '<<0,
}

Bitmap_Size :: struct {
    height, width : i16,
    size, x_ppem,
    y_ppem : Pos
}

CharMapRec :: struct {
    face : Face,
    encoding : Encoding,
    platform_id, encoding_id: u16
}

Encoding :: enum u32 {
    NONE = 0,

    MS_SYMBOL = 's' << 24 | 'y' << 16 | 'm' << 8 | 'b' << 0,
    UNICODE   = 'u' << 24 | 'n' << 16 | 'i' << 8 | 'c' << 0,

    SJIS      = 's' << 24 | 'j' << 16 | 'i' << 8 | 's' << 0,
    PRC       = 'g' << 24 | 'b' << 16 | ' ' << 8 | ' ' << 0,
    BIG5      = 'b' << 24 | 'i' << 16 | 'g' << 8 | '5' << 0,
    WANSUNG   = 'w' << 24 | 'a' << 16 | 'n' << 8 | 's' << 0,
    JOHAB     = 'j' << 24 | 'o' << 16 | 'h' << 8 | 'a' << 0,

    // /* for backward compatibility */
    GB2312     = PRC,
    MS_SJIS    = SJIS,
    MS_GB2312  = PRC,
    MS_BIG5    = BIG5,
    MS_WANSUNG = WANSUNG,
    MS_JOHAB   = JOHAB,

    ADOBE_STANDARD = 'A' << 24 | 'D' << 16 | 'O' << 8 | 'B' << 0,
    ADOBE_EXPERT   = 'A' << 24 | 'D' << 16 | 'B' << 8 | 'E' << 0,
    ADOBE_CUSTOM   = 'A' << 24 | 'D' << 16 | 'B' << 8 | 'C' << 0,
    ADOBE_LATIN_1  = 'l' << 24 | 'a' << 16 | 't' << 8 | '1' << 0,

    OLD_LATIN_2 = 'l' << 24 | 'a' << 16 | 't' << 8 | '2' << 0,
    APPLE_ROMAN = 'a' << 24 | 'r' << 16 | 'm' << 8 | 'n' << 0,
}

BBox :: struct {
    xMin, yMin, xMax, yMax : Pos
}

Size_Metrics :: struct {
    x_ppem,      /* horizontal pixels per EM               */
    y_ppem : u16,      /* vertical pixels per EM                 */

    x_scale,     /* scaling values used to convert font    */
    y_scale : Fixed,     /* units to 26.6 fractional pixels        */

    ascender,    /* ascender in 26.6 frac. pixels          */
    descender,   /* descender in 26.6 frac. pixels         */
    height,      /* text height in 26.6 frac. pixels       */
    max_advance : Pos /* max horizontal advance, in 26.6 pixels */
}

Size_Internal :: struct {
    module_data : rawptr,

    autohint_mode : Render_Mode,
    autohint_metrics : Size_Metrics,
}

Render_Mode :: enum {
    NORMAL = 0,
    LIGHT,
    MONO,
    LCD,
    LCD_V,
    SDF,
    MAX
}

SizeRec :: struct {
    face : Face,                /* parent face object              */
    generic : Generic,          /* generic pointer for client uses */
    metrics : Size_Metrics ,    /* size metrics                    */
    internal : ^Size_Internal,
}

Size_Request_Type :: enum {
    NOMINAL,
    REAL_DIM,
    BBOX,
    CELL,
    SCALES,
    MAX
}

Size_Request :: struct {
    type : Size_Request_Type,
    width, height : long,
    horiResolution, vertResolution : uint
}

Module_Constructor :: proc "c" ( module : Module ) -> Error

Module_Destructor :: proc "c" ( module : Module )

Module_Requester :: proc "c" (module : Module, name : cstring ) -> rawptr

Module_Class :: struct {
    module_flags : ulong,
    module_size : long,
    module_name : cstring,
    module_version, module_requires : Fixed,

    module_interface : rawptr,

    module_init : Module_Constructor,
    module_done : Module_Destructor,
    get_interface : Module_Requester
}

ModuleRec :: struct {
    clazz : ^Module_Class,
    library : Library,
    memory : Memory,
}

ListNodeRec :: struct {
    prev, next : ListNode,
    data : rawptr
}

List :: ^ListRec
ListRec :: struct {
    head, tail : ListNode
}

Alloc_Func :: proc "c" (memory : Memory, size : long) -> rawptr

Free_Func :: proc "c"( memory : Memory, block : rawptr )

Realloc_Func :: proc "c" (memory : Memory,
                          cur_size,new_size : long,
                          block : rawptr) -> rawptr
Memory :: ^MemoryRec

MemoryRec :: struct  {
    user : rawptr,
    alloc : Alloc_Func,
    free : Free_Func,
    realloc : Realloc_Func
}
Stream_IoFunc :: proc "c" (stream : Stream, offset : ulong, buffer : cstring,
                           count : ulong ) -> ulong

Stream_CloseFunc :: proc "c" ( stream : Stream )

StreamDesc :: struct #raw_union {
    value : long,
    pointer : rawptr,
}

StreamRec :: struct {
    base : ^u8,
    size,pos : ulong,

    descriptor,
    pathname : StreamDesc,
    read : Stream_IoFunc,
    close : Stream_CloseFunc,

    memory : Memory,
    cursor : ^u8,
    limit : ^u8
}

Parameter :: struct {
    tag : ulong,
    data : rawptr,
}

Face_InitFunc :: proc "c" ( stream : Stream,
                            face : Face,
                            typeface_index,num_params : i32,
                            parameters : ^Parameter ) -> Error

Face_DoneFunc :: proc "c" ( face : Face);

Size_InitFunc :: proc "c" ( size : Size ) -> Error

Size_DoneFunc :: proc "c"(size : Size );

Slot_InitFunc :: proc "c" ( slot : GlyphSlot ) -> Error

Slot_DoneFunc :: proc "c" ( slot : GlyphSlot )

Size_RequestFunc :: proc "c" ( size : Size,
                               req : Size_Request ) -> Error

Size_SelectFunc :: proc "c" ( size : Size,
                       size_index : ulong ) -> Error

Slot_LoadFunc :: proc "c" ( slot : GlyphSlot,
                            size : Size,
                            glyph_index : uint,
                            load_flags: i32) -> Error

Face_GetKerningFunc :: proc "c" ( face : Face,
                                  left_glyph, right_glyph : uint,
                                  kerning : ^Vector ) -> Error

Face_AttachFunc :: proc "c" ( face : Face,
                              stream : Stream ) -> Error

Face_GetAdvancesFunc :: proc "c" ( face : Face,
                                   first,count : uint,
                                   flags : i32,
                                   advances : ^Fixed ) -> Error

Driver_ClassRec :: struct {
    // is this a pointer?
    root : Module_Class,

    face_object_size,
    size_object_size,
    slot_object_size : long,

    init_face : Face_InitFunc,
    done_face : Face_DoneFunc,

    init_size : Size_InitFunc,
    done_size : Size_DoneFunc,

    init_slot : Slot_InitFunc,
    done_slot : Slot_DoneFunc,

    load_glyph : Slot_LoadFunc,

    get_kerning : Face_GetKerningFunc,
    attach_file : Face_AttachFunc,
    get_advances : Face_GetAdvancesFunc,

    /* since version 2.2 */
    request_size : Size_RequestFunc,
    select_size : Size_SelectFunc,
}

DriverRec :: struct {
    root : Module,
    clazz : Driver_Class,
    faces_list : List,
    glyph_loader : GlyphLoader
}

FaceRec :: struct {
    num_faces,
    face_index,

    face_flags,
    style_flags,

    num_glyphs : long,

    family_name,
    style_name : cstring,

    num_fixed_sizes : i32,
    available_sizes : ^Bitmap_Size,

    num_charmaps : i32,
    charmaps : ^CharMap,

    generic : Generic,

    /*# The following member variables (down to `underline_thickness`) */
    /*# are only relevant to scalable outlines; cf. @FT_Bitmap_Size    */
    /*# for bitmap fonts.                                              */
    bbox : BBox,

    units_per_EM : u16,
    ascender, descender,
    height,
    max_advance_width,
    max_advance_height,
    underline_position,
    underline_thickness : i16,

    glyph : GlyphSlot,
    size : ^Size,
    charmap : ^CharMap,

    /*@private begin */

    driver : ^Driver,
    memory : Memory,
    stream : ^Stream,

    sizes_list : List,

    autohint : Generic,   /* face-specific auto-hinter data */
    extensions : rawptr, /* unused                         */

    internal : Face_Internal
    /*@private end */

}

// Face_Internal :: distinct Handle

Pixel_Mode :: enum u8 {
    NONE = 0,
    MONO,
    GRAY,
    GRAY2,
    GRAY4,
    LCD,
    LCD_V,
    BGRA,
    MAX      /* do not remove */
}

Bitmap :: struct {
    rows, width : u32,
    pitch : i32,
    buffer : ^byte,
    num_grays : u16,
    pixel_mode : u8,
    palette_mode : u8,
    palette : rawptr,
}

Outline :: struct {
    n_contours,      /* number of contours in glyph        */
    n_points : i16,  /* number of points in the glyph      */

    points : ^Vector, /* the outline's points               */
    tags : cstring,   /* the points flags                   */
    contours : ^i16,  /* the contour end points             */

    flags : i32       /* outline masks                      */
}

Matrix :: struct {
    xx, xy : Fixed,
    yx, yy : Fixed
}

SubGlyph :: struct {
    index : i32,
    flags : u16,
    arg1, arg2 : u32,
    transform : Matrix,
}

GlyphLoad :: struct {
    outline : Outline,       /* outline                   */
    extra_points : [^]Vector,  /* extra points table        */
    extra_points2 : [^]Vector, /* second extra points table */
    num_subglyphs : uint, /* number of subglyphs       */
    subglyphs : SubGlyph     /* subglyphs                 */
}

GlyphLoader :: struct {
    memory : Memory,
    max_points,
    max_contours,
    max_subglyphs : uint,
    use_extra : Bool,

    base, current : GlyphLoad,

    other : rawptr,            /* for possible future extension? */
}

Slot_Internal :: ^Slot_InternalRec

Slot_InternalRec :: struct {
    loader : ^GlyphLoader,
    flags : uint,
    glyph_transformed : Bool,
    glyph_matrix : Matrix,
    glyph_delta : Vector,
    glyph_hints : rawptr,
    load_flags : i32,
}

GlyphSlotRec :: struct {
    library : Library,
    face    : Face,
    next    : GlyphSlot,
    glyph_index : u32 , /* new in 2.10; was reserved previously */
    generic : Generic,

    metrics : Glyph_Metrics,
    linearHoriAdvance,
    linearVertAdvance : Fixed,
    advance : Vector,

    format : Glyph_Format,

    bitmap : Bitmap,
    bitmap_left, bitmap_top : i32,

    outline : Outline,

    num_subglyphs : u32,
    subglyphs     : ^SubGlyph,

    control_data : rawptr,
    control_len : long,

    lsb_delta, rsb_delta : Pos,
    other : rawptr,

    internal : Slot_Internal
};

Error :: enum i32 {
    Ok = 0x00,
    Cannot_Open_Resource=0x01,
    Unknown_File_Format=0x02,
    Invalid_File_Format        =                0x03,
    Invalid_Version            =                0x04,
    Lower_Module_Version       =                0x05,
    Invalid_Argument           =                0x06,
    Unimplemented_Feature      =                0x07,
    Invalid_Table              =                0x08,
    Invalid_Offset             =                0x09,
    Array_Too_Large            =                0x0A,
    Missing_Module             =                0x0B,
    Missing_Property           =                0x0C,
    /* glyph/character errors */
    Invalid_Glyph_Index          =               0x10,
    Invalid_Character_Code       =               0x11,
    Invalid_Glyph_Format         =               0x12,
    Cannot_Render_Glyph          =               0x13,
    Invalid_Outline              =               0x14,
    Invalid_Composite            =               0x15,
    Too_Many_Hints               =               0x16,
    Invalid_Pixel_Size           =               0x17,
    Invalid_SVG_Document         =               0x18,

    /* handle errors */

    Invalid_Handle                 =             0x20,
    Invalid_Library_Handle         =             0x21,
    Invalid_Driver_Handle          =             0x22,
    Invalid_Face_Handle            =             0x23,
    Invalid_Size_Handle            =             0x24,
    Invalid_Slot_Handle            =             0x25,
    Invalid_CharMap_Handle         =             0x26,
    Invalid_Cache_Handle           =             0x27,
    Invalid_Stream_Handle          =             0x28,

    /* driver errors */

    Too_Many_Drivers               =             0x30,
    Too_Many_Extensions            =             0x31,

    /* memory errors */
    Out_Of_Memory                  =             0x40,
    Unlisted_Object                =             0x41,

    /* stream errors */
    Cannot_Open_Stream=                         0x51,
    Invalid_Stream_Seek=                        0x52,
    Invalid_Stream_Skip=                        0x53,
    Invalid_Stream_Read=                        0x54,
    Invalid_Stream_Operation=                   0x55,
    Invalid_Frame_Operation=                    0x56,
    Nested_Frame_Access=                        0x57,
    Invalid_Frame_Read=                         0x58,

    /* raster errors */
    Raster_Uninitialized=                       0x60,
    Raster_Corrupted=                           0x61,
    Raster_Overflow=                            0x62,
    Raster_Negative_Height=                     0x63,

    /* cache errors */

    Too_Many_Caches=                            0x70,

    /* TrueType and SFNT errors */
    Invalid_Opcode=                             0x80,
    Too_Few_Arguments=                          0x81,
    Stack_Overflow=                             0x82,
    Code_Overflow=                              0x83,
    Bad_Argument=                               0x84,
    Divide_By_Zero=                             0x85,
    Invalid_Reference=                          0x86,
    Debug_OpCode=                               0x87,
    ENDF_In_Exec_Stream=                        0x88,
    Nested_DEFS=                                0x89,
    Invalid_CodeRange=                          0x8A,
    Execution_Too_Long=                         0x8B,
    Too_Many_Function_Defs=                     0x8C,
    Too_Many_Instruction_Defs=                  0x8D,
    Table_Missing=                              0x8E,
    Horiz_Header_Missing=                       0x8F,
    Locations_Missing=                          0x90,
    Name_Table_Missing=                         0x91,
    CMap_Table_Missing=                         0x92,
    Hmtx_Table_Missing=                         0x93,
    Post_Table_Missing=                         0x94,
    Invalid_Horiz_Metrics=                      0x95,
    Invalid_CharMap_Format=                     0x96,
    Invalid_PPem=                               0x97,
    Invalid_Vert_Metrics=                       0x98,
    Could_Not_Find_Context=                     0x99,
    Invalid_Post_Table_Format=                  0x9A,
    Invalid_Post_Table=                         0x9B,
    DEF_In_Glyf_Bytecode=                       0x9C,
    Missing_Bitmap=                             0x9D,
    Missing_SVG_Hooks=                          0x9E,

    /* CFF=CID=and Type 1 errors */
    Syntax_Error=                               0xA0,
    Stack_Underflow=                            0xA1,
    Ignore=                                     0xA2,
    No_Unicode_Glyph_Name=                      0xA3,
    Glyph_Too_Big=                              0xA4,

    /* BDF errors */
    Missing_Startfont_Field = 0xB0 ,
    Missing_Font_Field=                          0xB1,
    Missing_Size_Field=                          0xB2,
    Missing_Fontboundingbox_Field=               0xB3,
    Missing_Chars_Field=                         0xB4,
    Missing_Startchar_Field=                     0xB5,
    Missing_Encoding_Field=                      0xB6,
    Missing_Bbx_Field=                          0xB7,
    Bbx_Too_Big=                                0xB8,
    Corrupted_Font_Header=                      0xB9,
    Corrupted_Font_Glyphs=                      0xBA,
}
