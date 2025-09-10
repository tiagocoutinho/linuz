import logging
import pathlib
import os
import re
import tempfile
import xml.etree.ElementTree

HEADERS = [
    "/usr/include/linux/v4l2-common.h",
    "/usr/include/linux/v4l2-controls.h",
    "/usr/include/linux/videodev2.h",
    "/usr/include/linux/v4l2-mediabus.h",
    "/usr/include/linux/v4l2-dv-timings.h",
    "/usr/include/linux/v4l2-subdev.h",
]

MACRO_RE = re.compile(r"#define[ \t]+(?P<name>[\w]+)[ \t]+(?P<value>.+)\s*")


class CEnum:
    def __init__(self, name, prefixes, type="u32"):
        self.name = name
        if isinstance(prefixes, str):
            prefixes = [prefixes]
        self.prefixes = prefixes
        self.type = type
        self.members = []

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
        name = cname[len(prefix):].lower()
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
    CEnum("IOC", "VIDIOC_"),
]

ENUM = """\
pub const {name} = enum({type}) {{
{values}
}};"""



TEMPLATE = """\
const cv4l2 = @cImport({{
{cincludes}
}});

const Device = @import("./device.zig");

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
    ASYNCIO: bool, // async O */
    STREAMING: bool, // streaming O ioctls */
    META_OUTPUT: bool, // Is a metadata output device
    TOUCH: bool, // Is a touch device
    IO_MC: bool, // Is input/output controlled by the media controller
    _RESERVED2: bool,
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

    text_structs = "\n".join(
        "pub const {name} = {cname};".format(**struct) for struct in structs
    )

    print(TEMPLATE.format(cincludes=text_cincludes, enums=text_enums, structs=text_structs))


def build_enum(node):
    if not (cname := node.get("name")):
        return
    name = cname_to_camelcase(cname)
    prefix = cname.upper() + "_"
    common_prefix = find_common_prefix(node)
    members = []
    values = set()
    for child in node:
        name = child.get("name")
        name = name.removeprefix(prefix)
        name = name.removeprefix(common_prefix)
        if name[0].isdigit():
            name = f"_{name}"
        name = name.lower() 
        if name in RESERVED:
            name = f"{name}_"
        ivalue = int(child.get("init"))
        members.append((name, f"cv4l2.{cname}"))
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


def get_structs(header_filename, xml_filename, decode_name):
    etree = xml.etree.ElementTree.parse(xml_filename)
    header_tag = etree.find(f"File[@name='{header_filename}']")
    struct_map = {}
    structs = []
    if header_tag is None:
        return structs
    header_id = header_tag.get("id")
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
        if name:
            name = decode_name(name)
        struct = CStruct(node, name, fields, pack)
        struct_map[struct.id] = struct
        structs.append(struct)
    for struct in structs:
        if struct.context_id != "_1":
            parent = struct_map.get(struct.context_id)
            if parent:
                parent.children[struct.id] = struct
                struct.parent = parent
            else:
                logging.error("Could not find parent")
        if not struct.name and struct.parent:
            struct.name = f"M{len(struct.parent.children)}"
    for struct in structs:
        for node in struct.node_members:
            name = node.get("name")
            base = find_xml_base_type(etree, struct, node.get("type"))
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


def build_struct(node):
    if not (cname := node.get("name")):
        return
    return {
        "name": cname_to_camelcase(cname),
        "cname": f"cv4l2.{cname}",
    }


def build_structs(tree, header_id):
    structs = {}
    for node in tree.findall(f"Struct[@file='{header_id}']"):
        if (struct := build_struct(node)) is None:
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
