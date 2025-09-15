import logging
import pathlib
import os
import re
import tempfile
import textwrap
import xml.etree.ElementTree


def counter(start=0):
    while True:
        yield start
        start += 1

count = counter()


HEADERS = [
    "/usr/include/linux/v4l2-common.h",
    "/usr/include/linux/v4l2-controls.h",
    "/usr/include/linux/videodev2.h",
    "/usr/include/linux/v4l2-mediabus.h",
    "/usr/include/linux/v4l2-dv-timings.h",
    "/usr/include/linux/v4l2-subdev.h",
]

MACRO_RE = re.compile(r"#define[ \t]+(?P<name>[\w]+)[ \t]+(?P<value>.+)\s*")

CTYPES_MAP = {
    "char*": "[:0]u8",
    "unsigned char": "u8",
    "signed char": "i8",
    "char": "i8",
    "short unsigned int": "u16",
    "short int": "i16",
    "unsigned int": "u32",
    "int": "i32",
    "long unsigned int": "u64",
    "long long unsigned int": "u64",
    "long int": "i64",
    "long long int": "i64",
    "void *": "[*]u8",
    "void": "null",
}


STRUCT_MAP = {
    "v4l2_mpeg_vbi_ITV0": "MpegVbiITV0",
}

class CStruct:
    def __init__(self, node, name, node_members, pack=False):
        self.node = node
        self.node_members = node_members
        self.pack = pack
        self.name = name
        self.parent = None
        self.fields = []
        self.children = {}
        self.is_anonymous = not self.name
        self.anonymous_fields = []

    @property
    def type(self):
        return self.node.tag

    @property
    def id(self):
        return self.node.get("id")

    @property
    def member_ids(self):
        return self.node.get("members").split()

    @property
    def context_id(self):
        return self.node.get("context")

    @property
    def is_root(self):
        return self.context_id == "_1"

    def __repr__(self):
        text = f"pub const {self.name} = extern struct {{\n"
        if self.children:
            children = "\n".join(str(child) for child in self.children.values())
            text += textwrap.indent(children, 4 * " ")
        if self.fields:
            fields = "\n".join(f'    {fname}: {ftype},' for fname, ftype in self.fields)
            text += fields
        text += "\n};"
        return text


class CEnum:
    def __init__(self, name, prefixes, type="u32", with_prefix=False):
        self.name = name
        if isinstance(prefixes, str):
            prefixes = [prefixes]
        self.prefixes = prefixes
        self.type = type
        self.members = []
        self.with_prefix = with_prefix

    def add_item(self, name, value):
        if self.empty:
            self.values = []
        self.values.append((name, value))

    @property
    def empty(self):
        return self.values is None

    def enum(self):
        return {
            "name": self.name,
            "members": self.members,
            "type": self.type,
        }


def lines(path: pathlib.Path):
    with path.open() as source:
        for line in source:
            yield line.strip()


def macro_lines(path):
    for line in lines(path):
        if line.startswith("#define"):
            matches = MACRO_RE.match(line)
            if matches:
                data = matches.groupdict()
                yield data["name"], data["value"]


def find_macro_enum(name, enums):
    for cenum in enums:
        for prefix in cenum.prefixes:
            if prefix in name:
                return cenum, prefix


def build_macro_enums(path, cenums, enums):
    for cname, _ in macro_lines(path):
        if "PRIVATE" in cname:
            continue
        if (cenum := find_macro_enum(cname, cenums)) is None:
            continue
        cenum, prefix = cenum
        if cenum.with_prefix:
            name = cname
        else:
            name = cname[len(prefix):]
        name = name.lower()
        if name[0].isdigit():
            name = f"_{name}"
        if (enum := enums.get(cenum.name)) is None:
            enum = {
                "name": cenum.name,
                "type": cenum.type,
                "members": [],
            }
            enums[cenum.name] = enum
        enum["members"].append((name, f"cv4l2.{cname}"))


def get_header_id(tree, header_filename):
    if (header_tag := tree.find(f"File[@name='{header_filename}']")) is None:
        return
    return header_tag.get("id")


def cname_to_camelcase(name, splitby="_"):
    name = name.removeprefix("v4l2_")
    return "".join(map(str.capitalize, name.split(splitby)))


def find_common_prefix(node):
    if len(node) < 2:
        return ""
    raw_names = [child.get("name") or "" for child in node]
    return os.path.commonprefix(raw_names)

RESERVED = {
'addrspace'  ,
'align'      ,
'allowzero'  ,
'and'        ,
'anyframe'   ,
'anytype'    ,
'asm'        ,
'break'      ,
'callconv'   ,
'catch'      ,
'comptime'   ,
'const'      ,
'continue'   ,
'defer'      ,
'else'       ,
'enum'       ,
'errdefer'   ,
'error'      ,
'export'     ,
'extern'     ,
'fn'         ,
'for'        ,
'if'         ,
'inline'     ,
'noalias'    ,
'nosuspend'  ,
'noinline'   ,
'opaque'     ,
'or'         ,
'orelse'     ,
'packed'     ,
'pub'        ,
'resume'     ,
'return'     ,
'linksection',
'struct'     ,
'suspend'    ,
'switch'     ,
'test'       ,
'threadlocal',
'try'        ,
'union'      ,
'unreachable',
'var'        ,
'volatile'   ,
'while'      ,
}

MACRO_ENUMS = [
    CEnum("PixelFmt", "V4L2_PIX_FMT_"),
    CEnum("MetaFmt", "V4L2_META_FMT_"),
    CEnum("TouchFmt", "V4L2_TCH_FMT_"),
    CEnum("SDRFmt", "V4L2_SDR_FMT_"),
    CEnum("InputType", "V4L2_INPUT_TYPE_"),
    CEnum("OutputType", "V4L2_OUTPUT_TYPE_"),
    CEnum("ControlClass", "V4L2_CTRL_CLASS_"),
    CEnum("ControlID", "V4L2_CID_"),
    CEnum("ControlWhichValue", "V4L2_CTRL_WHICH_"),
    CEnum("TimeCodeType", "V4L2_TC_TYPE_"),
    CEnum("EventType", "V4L2_EVENT_"),
    CEnum("Interlaced", ["V4L2_DV_PROGRESSIVE", "V4L2_DV_INTERLACED"], with_prefix=True),
    CEnum("IOC", "VIDIOC_"),
]

ENUM = """\
pub const {name} = enum({type}) {{
{values}
}};"""



TEMPLATE = """\
const std = @import("std");
const cv4l2 = @cImport({{
{cincludes}
}});

pub const func = @import("./func.zig");
pub const Device = @import("./device.zig");

pub const PathIterator = func.PathIterator;

const timeval = std.c.timeval;
const timespec = std.c.timespec;

{enums}

pub const Capabilities = packed struct(u32) {{
    VIDEO_CAPTURE: bool, // Is a video capture device
    VIDEO_OUTPUT: bool, // Is a video output device
    VIDEO_OVERLAY: bool, // Can do video overlay
    _RESERVED1: bool,
    VBI_CAPTURE: bool, // Is a raw VBI capture device
    VBI_OUTPUT: bool, // Is a raw VBI output device
    SLICED_VBI_CAPTURE: bool, // Is a sliced VBI capture device
    SLICED_VBI_OUTPUT: bool, // Is a sliced VBI output device
    RDS_CAPTURE: bool, // RDS data capture
    VIDEO_OUTPUT_OVERLAY: bool, // Can do video output overlay
    HW_FREQ_SEEK: bool, // Can do hardware frequency seek
    RDS_OUTPUT: bool, // Is an RDS encoder
    VIDEO_CAPTURE_MPLANE: bool,
    VIDEO_OUTPUT_MPLANE: bool,
    VIDEO_M2M_MPLANE: bool,
    VIDEO_M2M: bool,
    TUNER: bool, // has a tuner
    AUDIO: bool, // has audio support
    RADIO: bool, // is a radio device
    MODULATOR: bool, // has a modulator
    SDR_CAPTURE: bool, // Is a SDR capture device
    EXT_PIX_FORMAT: bool, // Supports the extended pixel format
    SDR_OUTPUT: bool, // Is a SDR output device
    META_CAPTURE: bool, // Is a metadata capture device
    READWRITE: bool, // reawrite systemcalls */
    _RESERVED2: bool, // async O */
    STREAMING: bool, // streaming O ioctls */
    META_OUTPUT: bool, // Is a metadata output device
    TOUCH: bool, // Is a touch device
    IO_MC: bool, // Is input/output controlled by the media controller
    _RESERVED3: bool,
    DEVICE_CAPS: bool, // sets device capabilities field
}};

{structs}

"""


def out(cincludes, enums, structs):
    text_cincludes = "\n".join(
        '    @cInclude("{file}");'.format(**cinclude)
        for cinclude in cincludes
    )

    text_enums = []
    for enum in enums:
        values = "\n".join(f"    {name} = {value}," for name, value in enum["members"])
        text_enums.append(ENUM.format(values=values, **enum))
    text_enums = "\n\n".join(text_enums)

    text_structs = "\n\n".join(
        repr(struct) for struct in structs if struct.is_root
    )

    print(TEMPLATE.format(cincludes=text_cincludes, enums=text_enums, structs=text_structs))


def build_enum(node):
    if not (cname := node.get("name")):
        return
    prefix = cname.upper() + "_"
    common_prefix = find_common_prefix(node)
    members = []
    values = set()
    for child in node:
        child_cname = child.get("name")
        child_name = child_cname
        child_name = child_name.removeprefix(prefix)
        child_name = child_name.removeprefix(common_prefix)
        if child_name[0].isdigit():
            child_name = f"_{child_name}"
        child_name = child_name.lower() 
        if child_name in RESERVED:
            child_name = f"{child_name}_"
        ivalue = int(child.get("init"))
        members.append((child_name, f"cv4l2.{child_cname}"))
        values.add(ivalue)
    size = node.get("size")
    type_ = ("i" if min(values) < 0 else "u") + size
    return {
        "name": cname_to_camelcase(cname),
        "members": members,
        "type": type_,
    }


def build_enums(tree, header_id):
    for node in tree.findall(f"Enumeration[@file='{header_id}']"):
        if (enum := build_enum(node)) is None:
            continue
        yield enum


def find_xml_base_type(etree, context, type_id, lib):
    while True:
        node = etree.find(f"*[@id='{type_id}']")
        if node is None:
            return        
        nid = node.get("id")
        if node.tag == "Struct":
            if nid in lib:
                return lib[nid].name, nid
            name = get_node_name(etree, node)
            if name.startswith("v4l2_"):
                name = cname_to_camelcase(name)  
            return name, nid
        elif node.tag == "FundamentalType":
            return CTYPES_MAP[node.get("name")], nid
        elif node.tag == "PointerType":
            name, base_id = find_xml_base_type(etree, context, node.get("type"), lib)
            if name.startswith("v4l2_"):
                name = cname_to_camelcase(name)
            return f"*{name}", base_id
        elif node.tag == "Union":
            return node.get("name"), nid
        elif node.tag == "ArrayType":
            name, base_id = find_xml_base_type(etree, context, node.get("type"), lib)
            nmax = node.get("max")
            if nmax:
                n = int(nmax) + 1
                if name in {"u8"}:
                    n = f"{n-1}:0"
                return f"[{n}]{name}", base_id
            else:
                return f"*{name}", base_id

        type_id = node.get("type")


def get_node_name(etree, node):
    name = node.get("name")
    if name:
        return name
    node_id = node.get("id")
    etype = etree.find(f"ElaboratedType[@type='{node_id}']")
    if etype is None:
        return None
    etype_id = etype.get("id")
    typedef = etree.find(f"Typedef[@type='{etype_id}']")
    if typedef is None:
        return None
    return typedef.get("name")


def build_structs(etree, header_id):
    struct_map = {}
    structs = []
    nodes = [node for node in etree.findall(f"*[@file='{header_id}']") if node.tag in {"Union", "Struct"}]
    for node in nodes:
        members = node.get("members")
        if members is not None:
            member_ids = node.get("members").split()
        else:
            # Handle empty structure case
            member_ids = []
        fields = (etree.find(f"*[@id='{member_id}']") for member_id in member_ids)
        fields = [field for field in fields if field.tag not in {"Union", "Struct", "Unimplemented"}]
        align = node.get("align")
        if align is None:
            pack = False
        else:
            pack = int(align) == 8
        name = get_node_name(etree, node)            
        name = STRUCT_MAP.get(name, name)
        if name:
            name = cname_to_camelcase(name)
        struct = CStruct(node, name, fields, pack)
        struct_map[struct.id] = struct
        structs.append(struct)
    for struct in structs:
        if not struct.is_root:
            parent = struct_map.get(struct.context_id)
            if parent:
                parent.children[struct.id] = struct
                struct.parent = parent
            else:
                logging.error("Could not find parent")
        if not struct.name and struct.parent:
            n = next(count)
            struct.name = f"M{n}"
    for struct in structs:
        for node in struct.node_members:
            name = node.get("name")
            base = find_xml_base_type(etree, struct, node.get("type"), struct_map)
            if base is None:
                logging.warning("unknown field for %s", struct.name)
            else:
                base_type, base_id = base
                child = struct.children.get(base_id)
                if child is not None:
                    if not name:
                        name = child.name.lower()
                        struct.anonymous_fields.append(name)
                    if not base_type:
                        base_type = f"{struct.name}.{child.name}"
            struct.fields.append((name, base_type))

    return structs


def _build_struct(node):
    if not (cname := node.get("name")):
        return
    return {
        "name": cname_to_camelcase(cname),
        "cname": f"cv4l2.{cname}",
    }


def _build_structs(tree, header_id):
    structs = {}
    for node in tree.findall(f"Struct[@file='{header_id}']"):
        if (struct := _build_struct(node)) is None:
            continue
        if struct["name"] in structs:
            struct["name"] += "_"
        structs[struct["name"]] = struct
    return list(structs.values())


def run(name="V4L2"):
    logging.basicConfig(level="INFO")
    logging.info("Starting %s...", name)
    temp_dir = pathlib.Path(tempfile.mkdtemp())

    enum_macros = {}
    enums, structs = [], []
    cincludes = []

    for header in HEADERS:
        header = pathlib.Path(header)
        logging.info("  Building %s for %s...", header, name)
        cincludes.append({
            "name": header.stem, 
            "file": f"linux/{header.name}",
        })

        xml_filename = temp_dir / header.with_suffix(".xml").name
        cmd = f"castxml --castxml-output=1.0.0 -o {xml_filename} {header}"
        assert os.system(cmd) == 0
        tree = xml.etree.ElementTree.parse(xml_filename)
        if (header_id := get_header_id(tree, header)) is None:
            continue
        build_macro_enums(header, MACRO_ENUMS, enum_macros)
        enums += build_enums(tree, header_id)
        structs += build_structs(tree, header_id)
    enums = list(enum_macros.values()) + enums
    out(cincludes, enums, structs)
        

run()
