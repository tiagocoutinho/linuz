const std = @import("std");
const cv4l2 = @cImport({
    @cInclude("linux/v4l2-common.h");
    @cInclude("linux/v4l2-controls.h");
    @cInclude("linux/videodev2.h");
    @cInclude("linux/v4l2-mediabus.h");
    @cInclude("linux/v4l2-dv-timings.h");
    @cInclude("linux/v4l2-subdev.h");
});

const Device = @import("./device.zig");

const timeval = std.c.timeval;
const timespec = std.c.timespec;

pub const PixelFormat = enum(u32) {
    rgb332 = cv4l2.V4L2_PIX_FMT_RGB332,
    rgb444 = cv4l2.V4L2_PIX_FMT_RGB444,
    argb444 = cv4l2.V4L2_PIX_FMT_ARGB444,
    xrgb444 = cv4l2.V4L2_PIX_FMT_XRGB444,
    rgba444 = cv4l2.V4L2_PIX_FMT_RGBA444,
    rgbx444 = cv4l2.V4L2_PIX_FMT_RGBX444,
    abgr444 = cv4l2.V4L2_PIX_FMT_ABGR444,
    xbgr444 = cv4l2.V4L2_PIX_FMT_XBGR444,
    bgra444 = cv4l2.V4L2_PIX_FMT_BGRA444,
    bgrx444 = cv4l2.V4L2_PIX_FMT_BGRX444,
    rgb555 = cv4l2.V4L2_PIX_FMT_RGB555,
    argb555 = cv4l2.V4L2_PIX_FMT_ARGB555,
    xrgb555 = cv4l2.V4L2_PIX_FMT_XRGB555,
    rgba555 = cv4l2.V4L2_PIX_FMT_RGBA555,
    rgbx555 = cv4l2.V4L2_PIX_FMT_RGBX555,
    abgr555 = cv4l2.V4L2_PIX_FMT_ABGR555,
    xbgr555 = cv4l2.V4L2_PIX_FMT_XBGR555,
    bgra555 = cv4l2.V4L2_PIX_FMT_BGRA555,
    bgrx555 = cv4l2.V4L2_PIX_FMT_BGRX555,
    rgb565 = cv4l2.V4L2_PIX_FMT_RGB565,
    rgb555x = cv4l2.V4L2_PIX_FMT_RGB555X,
    argb555x = cv4l2.V4L2_PIX_FMT_ARGB555X,
    xrgb555x = cv4l2.V4L2_PIX_FMT_XRGB555X,
    rgb565x = cv4l2.V4L2_PIX_FMT_RGB565X,
    bgr666 = cv4l2.V4L2_PIX_FMT_BGR666,
    bgr24 = cv4l2.V4L2_PIX_FMT_BGR24,
    rgb24 = cv4l2.V4L2_PIX_FMT_RGB24,
    bgr32 = cv4l2.V4L2_PIX_FMT_BGR32,
    abgr32 = cv4l2.V4L2_PIX_FMT_ABGR32,
    xbgr32 = cv4l2.V4L2_PIX_FMT_XBGR32,
    bgra32 = cv4l2.V4L2_PIX_FMT_BGRA32,
    bgrx32 = cv4l2.V4L2_PIX_FMT_BGRX32,
    rgb32 = cv4l2.V4L2_PIX_FMT_RGB32,
    rgba32 = cv4l2.V4L2_PIX_FMT_RGBA32,
    rgbx32 = cv4l2.V4L2_PIX_FMT_RGBX32,
    argb32 = cv4l2.V4L2_PIX_FMT_ARGB32,
    xrgb32 = cv4l2.V4L2_PIX_FMT_XRGB32,
    rgbx1010102 = cv4l2.V4L2_PIX_FMT_RGBX1010102,
    rgba1010102 = cv4l2.V4L2_PIX_FMT_RGBA1010102,
    argb2101010 = cv4l2.V4L2_PIX_FMT_ARGB2101010,
    bgr48_12 = cv4l2.V4L2_PIX_FMT_BGR48_12,
    abgr64_12 = cv4l2.V4L2_PIX_FMT_ABGR64_12,
    grey = cv4l2.V4L2_PIX_FMT_GREY,
    y4 = cv4l2.V4L2_PIX_FMT_Y4,
    y6 = cv4l2.V4L2_PIX_FMT_Y6,
    y10 = cv4l2.V4L2_PIX_FMT_Y10,
    y12 = cv4l2.V4L2_PIX_FMT_Y12,
    y012 = cv4l2.V4L2_PIX_FMT_Y012,
    y14 = cv4l2.V4L2_PIX_FMT_Y14,
    y16 = cv4l2.V4L2_PIX_FMT_Y16,
    y16_be = cv4l2.V4L2_PIX_FMT_Y16_BE,
    y10bpack = cv4l2.V4L2_PIX_FMT_Y10BPACK,
    y10p = cv4l2.V4L2_PIX_FMT_Y10P,
    ipu3_y10 = cv4l2.V4L2_PIX_FMT_IPU3_Y10,
    pal8 = cv4l2.V4L2_PIX_FMT_PAL8,
    uv8 = cv4l2.V4L2_PIX_FMT_UV8,
    yuyv = cv4l2.V4L2_PIX_FMT_YUYV,
    yyuv = cv4l2.V4L2_PIX_FMT_YYUV,
    yvyu = cv4l2.V4L2_PIX_FMT_YVYU,
    uyvy = cv4l2.V4L2_PIX_FMT_UYVY,
    vyuy = cv4l2.V4L2_PIX_FMT_VYUY,
    y41p = cv4l2.V4L2_PIX_FMT_Y41P,
    yuv444 = cv4l2.V4L2_PIX_FMT_YUV444,
    yuv555 = cv4l2.V4L2_PIX_FMT_YUV555,
    yuv565 = cv4l2.V4L2_PIX_FMT_YUV565,
    yuv24 = cv4l2.V4L2_PIX_FMT_YUV24,
    yuv32 = cv4l2.V4L2_PIX_FMT_YUV32,
    ayuv32 = cv4l2.V4L2_PIX_FMT_AYUV32,
    xyuv32 = cv4l2.V4L2_PIX_FMT_XYUV32,
    vuya32 = cv4l2.V4L2_PIX_FMT_VUYA32,
    vuyx32 = cv4l2.V4L2_PIX_FMT_VUYX32,
    yuva32 = cv4l2.V4L2_PIX_FMT_YUVA32,
    yuvx32 = cv4l2.V4L2_PIX_FMT_YUVX32,
    m420 = cv4l2.V4L2_PIX_FMT_M420,
    yuv48_12 = cv4l2.V4L2_PIX_FMT_YUV48_12,
    y210 = cv4l2.V4L2_PIX_FMT_Y210,
    y212 = cv4l2.V4L2_PIX_FMT_Y212,
    y216 = cv4l2.V4L2_PIX_FMT_Y216,
    nv12 = cv4l2.V4L2_PIX_FMT_NV12,
    nv21 = cv4l2.V4L2_PIX_FMT_NV21,
    nv16 = cv4l2.V4L2_PIX_FMT_NV16,
    nv61 = cv4l2.V4L2_PIX_FMT_NV61,
    nv24 = cv4l2.V4L2_PIX_FMT_NV24,
    nv42 = cv4l2.V4L2_PIX_FMT_NV42,
    p010 = cv4l2.V4L2_PIX_FMT_P010,
    p012 = cv4l2.V4L2_PIX_FMT_P012,
    nv12m = cv4l2.V4L2_PIX_FMT_NV12M,
    nv21m = cv4l2.V4L2_PIX_FMT_NV21M,
    nv16m = cv4l2.V4L2_PIX_FMT_NV16M,
    nv61m = cv4l2.V4L2_PIX_FMT_NV61M,
    p012m = cv4l2.V4L2_PIX_FMT_P012M,
    yuv410 = cv4l2.V4L2_PIX_FMT_YUV410,
    yvu410 = cv4l2.V4L2_PIX_FMT_YVU410,
    yuv411p = cv4l2.V4L2_PIX_FMT_YUV411P,
    yuv420 = cv4l2.V4L2_PIX_FMT_YUV420,
    yvu420 = cv4l2.V4L2_PIX_FMT_YVU420,
    yuv422p = cv4l2.V4L2_PIX_FMT_YUV422P,
    yuv420m = cv4l2.V4L2_PIX_FMT_YUV420M,
    yvu420m = cv4l2.V4L2_PIX_FMT_YVU420M,
    yuv422m = cv4l2.V4L2_PIX_FMT_YUV422M,
    yvu422m = cv4l2.V4L2_PIX_FMT_YVU422M,
    yuv444m = cv4l2.V4L2_PIX_FMT_YUV444M,
    yvu444m = cv4l2.V4L2_PIX_FMT_YVU444M,
    nv12_4l4 = cv4l2.V4L2_PIX_FMT_NV12_4L4,
    nv12_16l16 = cv4l2.V4L2_PIX_FMT_NV12_16L16,
    nv12_32l32 = cv4l2.V4L2_PIX_FMT_NV12_32L32,
    nv15_4l4 = cv4l2.V4L2_PIX_FMT_NV15_4L4,
    p010_4l4 = cv4l2.V4L2_PIX_FMT_P010_4L4,
    nv12_8l128 = cv4l2.V4L2_PIX_FMT_NV12_8L128,
    nv12_10be_8l128 = cv4l2.V4L2_PIX_FMT_NV12_10BE_8L128,
    nv12mt = cv4l2.V4L2_PIX_FMT_NV12MT,
    nv12mt_16x16 = cv4l2.V4L2_PIX_FMT_NV12MT_16X16,
    nv12m_8l128 = cv4l2.V4L2_PIX_FMT_NV12M_8L128,
    nv12m_10be_8l128 = cv4l2.V4L2_PIX_FMT_NV12M_10BE_8L128,
    sbggr8 = cv4l2.V4L2_PIX_FMT_SBGGR8,
    sgbrg8 = cv4l2.V4L2_PIX_FMT_SGBRG8,
    sgrbg8 = cv4l2.V4L2_PIX_FMT_SGRBG8,
    srggb8 = cv4l2.V4L2_PIX_FMT_SRGGB8,
    sbggr10 = cv4l2.V4L2_PIX_FMT_SBGGR10,
    sgbrg10 = cv4l2.V4L2_PIX_FMT_SGBRG10,
    sgrbg10 = cv4l2.V4L2_PIX_FMT_SGRBG10,
    srggb10 = cv4l2.V4L2_PIX_FMT_SRGGB10,
    sbggr10p = cv4l2.V4L2_PIX_FMT_SBGGR10P,
    sgbrg10p = cv4l2.V4L2_PIX_FMT_SGBRG10P,
    sgrbg10p = cv4l2.V4L2_PIX_FMT_SGRBG10P,
    srggb10p = cv4l2.V4L2_PIX_FMT_SRGGB10P,
    sbggr10alaw8 = cv4l2.V4L2_PIX_FMT_SBGGR10ALAW8,
    sgbrg10alaw8 = cv4l2.V4L2_PIX_FMT_SGBRG10ALAW8,
    sgrbg10alaw8 = cv4l2.V4L2_PIX_FMT_SGRBG10ALAW8,
    srggb10alaw8 = cv4l2.V4L2_PIX_FMT_SRGGB10ALAW8,
    sbggr10dpcm8 = cv4l2.V4L2_PIX_FMT_SBGGR10DPCM8,
    sgbrg10dpcm8 = cv4l2.V4L2_PIX_FMT_SGBRG10DPCM8,
    sgrbg10dpcm8 = cv4l2.V4L2_PIX_FMT_SGRBG10DPCM8,
    srggb10dpcm8 = cv4l2.V4L2_PIX_FMT_SRGGB10DPCM8,
    sbggr12 = cv4l2.V4L2_PIX_FMT_SBGGR12,
    sgbrg12 = cv4l2.V4L2_PIX_FMT_SGBRG12,
    sgrbg12 = cv4l2.V4L2_PIX_FMT_SGRBG12,
    srggb12 = cv4l2.V4L2_PIX_FMT_SRGGB12,
    sbggr12p = cv4l2.V4L2_PIX_FMT_SBGGR12P,
    sgbrg12p = cv4l2.V4L2_PIX_FMT_SGBRG12P,
    sgrbg12p = cv4l2.V4L2_PIX_FMT_SGRBG12P,
    srggb12p = cv4l2.V4L2_PIX_FMT_SRGGB12P,
    sbggr14 = cv4l2.V4L2_PIX_FMT_SBGGR14,
    sgbrg14 = cv4l2.V4L2_PIX_FMT_SGBRG14,
    sgrbg14 = cv4l2.V4L2_PIX_FMT_SGRBG14,
    srggb14 = cv4l2.V4L2_PIX_FMT_SRGGB14,
    sbggr14p = cv4l2.V4L2_PIX_FMT_SBGGR14P,
    sgbrg14p = cv4l2.V4L2_PIX_FMT_SGBRG14P,
    sgrbg14p = cv4l2.V4L2_PIX_FMT_SGRBG14P,
    srggb14p = cv4l2.V4L2_PIX_FMT_SRGGB14P,
    sbggr16 = cv4l2.V4L2_PIX_FMT_SBGGR16,
    sgbrg16 = cv4l2.V4L2_PIX_FMT_SGBRG16,
    sgrbg16 = cv4l2.V4L2_PIX_FMT_SGRBG16,
    srggb16 = cv4l2.V4L2_PIX_FMT_SRGGB16,
    hsv24 = cv4l2.V4L2_PIX_FMT_HSV24,
    hsv32 = cv4l2.V4L2_PIX_FMT_HSV32,
    mjpeg = cv4l2.V4L2_PIX_FMT_MJPEG,
    jpeg = cv4l2.V4L2_PIX_FMT_JPEG,
    dv = cv4l2.V4L2_PIX_FMT_DV,
    mpeg = cv4l2.V4L2_PIX_FMT_MPEG,
    h264 = cv4l2.V4L2_PIX_FMT_H264,
    h264_no_sc = cv4l2.V4L2_PIX_FMT_H264_NO_SC,
    h264_mvc = cv4l2.V4L2_PIX_FMT_H264_MVC,
    h263 = cv4l2.V4L2_PIX_FMT_H263,
    mpeg1 = cv4l2.V4L2_PIX_FMT_MPEG1,
    mpeg2 = cv4l2.V4L2_PIX_FMT_MPEG2,
    mpeg2_slice = cv4l2.V4L2_PIX_FMT_MPEG2_SLICE,
    mpeg4 = cv4l2.V4L2_PIX_FMT_MPEG4,
    xvid = cv4l2.V4L2_PIX_FMT_XVID,
    vc1_annex_g = cv4l2.V4L2_PIX_FMT_VC1_ANNEX_G,
    vc1_annex_l = cv4l2.V4L2_PIX_FMT_VC1_ANNEX_L,
    vp8 = cv4l2.V4L2_PIX_FMT_VP8,
    vp8_frame = cv4l2.V4L2_PIX_FMT_VP8_FRAME,
    vp9 = cv4l2.V4L2_PIX_FMT_VP9,
    vp9_frame = cv4l2.V4L2_PIX_FMT_VP9_FRAME,
    hevc = cv4l2.V4L2_PIX_FMT_HEVC,
    fwht = cv4l2.V4L2_PIX_FMT_FWHT,
    fwht_stateless = cv4l2.V4L2_PIX_FMT_FWHT_STATELESS,
    h264_slice = cv4l2.V4L2_PIX_FMT_H264_SLICE,
    hevc_slice = cv4l2.V4L2_PIX_FMT_HEVC_SLICE,
    av1_frame = cv4l2.V4L2_PIX_FMT_AV1_FRAME,
    spk = cv4l2.V4L2_PIX_FMT_SPK,
    rv30 = cv4l2.V4L2_PIX_FMT_RV30,
    rv40 = cv4l2.V4L2_PIX_FMT_RV40,
    cpia1 = cv4l2.V4L2_PIX_FMT_CPIA1,
    wnva = cv4l2.V4L2_PIX_FMT_WNVA,
    sn9c10x = cv4l2.V4L2_PIX_FMT_SN9C10X,
    sn9c20x_i420 = cv4l2.V4L2_PIX_FMT_SN9C20X_I420,
    pwc1 = cv4l2.V4L2_PIX_FMT_PWC1,
    pwc2 = cv4l2.V4L2_PIX_FMT_PWC2,
    et61x251 = cv4l2.V4L2_PIX_FMT_ET61X251,
    spca501 = cv4l2.V4L2_PIX_FMT_SPCA501,
    spca505 = cv4l2.V4L2_PIX_FMT_SPCA505,
    spca508 = cv4l2.V4L2_PIX_FMT_SPCA508,
    spca561 = cv4l2.V4L2_PIX_FMT_SPCA561,
    pac207 = cv4l2.V4L2_PIX_FMT_PAC207,
    mr97310a = cv4l2.V4L2_PIX_FMT_MR97310A,
    jl2005bcd = cv4l2.V4L2_PIX_FMT_JL2005BCD,
    sn9c2028 = cv4l2.V4L2_PIX_FMT_SN9C2028,
    sq905c = cv4l2.V4L2_PIX_FMT_SQ905C,
    pjpg = cv4l2.V4L2_PIX_FMT_PJPG,
    ov511 = cv4l2.V4L2_PIX_FMT_OV511,
    ov518 = cv4l2.V4L2_PIX_FMT_OV518,
    stv0680 = cv4l2.V4L2_PIX_FMT_STV0680,
    tm6000 = cv4l2.V4L2_PIX_FMT_TM6000,
    cit_yyvyuy = cv4l2.V4L2_PIX_FMT_CIT_YYVYUY,
    konica420 = cv4l2.V4L2_PIX_FMT_KONICA420,
    jpgl = cv4l2.V4L2_PIX_FMT_JPGL,
    se401 = cv4l2.V4L2_PIX_FMT_SE401,
    s5c_uyvy_jpg = cv4l2.V4L2_PIX_FMT_S5C_UYVY_JPG,
    y8i = cv4l2.V4L2_PIX_FMT_Y8I,
    y12i = cv4l2.V4L2_PIX_FMT_Y12I,
    z16 = cv4l2.V4L2_PIX_FMT_Z16,
    mt21c = cv4l2.V4L2_PIX_FMT_MT21C,
    mm21 = cv4l2.V4L2_PIX_FMT_MM21,
    mt2110t = cv4l2.V4L2_PIX_FMT_MT2110T,
    mt2110r = cv4l2.V4L2_PIX_FMT_MT2110R,
    inzi = cv4l2.V4L2_PIX_FMT_INZI,
    cnf4 = cv4l2.V4L2_PIX_FMT_CNF4,
    hi240 = cv4l2.V4L2_PIX_FMT_HI240,
    qc08c = cv4l2.V4L2_PIX_FMT_QC08C,
    qc10c = cv4l2.V4L2_PIX_FMT_QC10C,
    ajpg = cv4l2.V4L2_PIX_FMT_AJPG,
    hextile = cv4l2.V4L2_PIX_FMT_HEXTILE,
    ipu3_sbggr10 = cv4l2.V4L2_PIX_FMT_IPU3_SBGGR10,
    ipu3_sgbrg10 = cv4l2.V4L2_PIX_FMT_IPU3_SGBRG10,
    ipu3_sgrbg10 = cv4l2.V4L2_PIX_FMT_IPU3_SGRBG10,
    ipu3_srggb10 = cv4l2.V4L2_PIX_FMT_IPU3_SRGGB10,
    priv_magic = cv4l2.V4L2_PIX_FMT_PRIV_MAGIC,
    flag_premul_alpha = cv4l2.V4L2_PIX_FMT_FLAG_PREMUL_ALPHA,
    flag_set_csc = cv4l2.V4L2_PIX_FMT_FLAG_SET_CSC,
    hm12 = cv4l2.V4L2_PIX_FMT_HM12,
    sunxi_tiled_nv12 = cv4l2.V4L2_PIX_FMT_SUNXI_TILED_NV12,
};

pub const IOC = enum(u32) {
    querycap = cv4l2.VIDIOC_QUERYCAP,
    enum_fmt = cv4l2.VIDIOC_ENUM_FMT,
    g_fmt = cv4l2.VIDIOC_G_FMT,
    s_fmt = cv4l2.VIDIOC_S_FMT,
    reqbufs = cv4l2.VIDIOC_REQBUFS,
    querybuf = cv4l2.VIDIOC_QUERYBUF,
    g_fbuf = cv4l2.VIDIOC_G_FBUF,
    s_fbuf = cv4l2.VIDIOC_S_FBUF,
    overlay = cv4l2.VIDIOC_OVERLAY,
    qbuf = cv4l2.VIDIOC_QBUF,
    expbuf = cv4l2.VIDIOC_EXPBUF,
    dqbuf = cv4l2.VIDIOC_DQBUF,
    streamon = cv4l2.VIDIOC_STREAMON,
    streamoff = cv4l2.VIDIOC_STREAMOFF,
    g_parm = cv4l2.VIDIOC_G_PARM,
    s_parm = cv4l2.VIDIOC_S_PARM,
    g_std = cv4l2.VIDIOC_G_STD,
    s_std = cv4l2.VIDIOC_S_STD,
    enumstd = cv4l2.VIDIOC_ENUMSTD,
    enuminput = cv4l2.VIDIOC_ENUMINPUT,
    g_ctrl = cv4l2.VIDIOC_G_CTRL,
    s_ctrl = cv4l2.VIDIOC_S_CTRL,
    g_tuner = cv4l2.VIDIOC_G_TUNER,
    s_tuner = cv4l2.VIDIOC_S_TUNER,
    g_audio = cv4l2.VIDIOC_G_AUDIO,
    s_audio = cv4l2.VIDIOC_S_AUDIO,
    queryctrl = cv4l2.VIDIOC_QUERYCTRL,
    querymenu = cv4l2.VIDIOC_QUERYMENU,
    g_input = cv4l2.VIDIOC_G_INPUT,
    s_input = cv4l2.VIDIOC_S_INPUT,
    g_edid = cv4l2.VIDIOC_G_EDID,
    s_edid = cv4l2.VIDIOC_S_EDID,
    g_output = cv4l2.VIDIOC_G_OUTPUT,
    s_output = cv4l2.VIDIOC_S_OUTPUT,
    enumoutput = cv4l2.VIDIOC_ENUMOUTPUT,
    g_audout = cv4l2.VIDIOC_G_AUDOUT,
    s_audout = cv4l2.VIDIOC_S_AUDOUT,
    g_modulator = cv4l2.VIDIOC_G_MODULATOR,
    s_modulator = cv4l2.VIDIOC_S_MODULATOR,
    g_frequency = cv4l2.VIDIOC_G_FREQUENCY,
    s_frequency = cv4l2.VIDIOC_S_FREQUENCY,
    cropcap = cv4l2.VIDIOC_CROPCAP,
    g_crop = cv4l2.VIDIOC_G_CROP,
    s_crop = cv4l2.VIDIOC_S_CROP,
    g_jpegcomp = cv4l2.VIDIOC_G_JPEGCOMP,
    s_jpegcomp = cv4l2.VIDIOC_S_JPEGCOMP,
    querystd = cv4l2.VIDIOC_QUERYSTD,
    try_fmt = cv4l2.VIDIOC_TRY_FMT,
    enumaudio = cv4l2.VIDIOC_ENUMAUDIO,
    enumaudout = cv4l2.VIDIOC_ENUMAUDOUT,
    g_priority = cv4l2.VIDIOC_G_PRIORITY,
    s_priority = cv4l2.VIDIOC_S_PRIORITY,
    g_sliced_vbi_cap = cv4l2.VIDIOC_G_SLICED_VBI_CAP,
    log_status = cv4l2.VIDIOC_LOG_STATUS,
    g_ext_ctrls = cv4l2.VIDIOC_G_EXT_CTRLS,
    s_ext_ctrls = cv4l2.VIDIOC_S_EXT_CTRLS,
    try_ext_ctrls = cv4l2.VIDIOC_TRY_EXT_CTRLS,
    enum_framesizes = cv4l2.VIDIOC_ENUM_FRAMESIZES,
    enum_frameintervals = cv4l2.VIDIOC_ENUM_FRAMEINTERVALS,
    g_enc_index = cv4l2.VIDIOC_G_ENC_INDEX,
    encoder_cmd = cv4l2.VIDIOC_ENCODER_CMD,
    try_encoder_cmd = cv4l2.VIDIOC_TRY_ENCODER_CMD,
    dbg_s_register = cv4l2.VIDIOC_DBG_S_REGISTER,
    dbg_g_register = cv4l2.VIDIOC_DBG_G_REGISTER,
    s_hw_freq_seek = cv4l2.VIDIOC_S_HW_FREQ_SEEK,
    s_dv_timings = cv4l2.VIDIOC_S_DV_TIMINGS,
    g_dv_timings = cv4l2.VIDIOC_G_DV_TIMINGS,
    dqevent = cv4l2.VIDIOC_DQEVENT,
    subscribe_event = cv4l2.VIDIOC_SUBSCRIBE_EVENT,
    unsubscribe_event = cv4l2.VIDIOC_UNSUBSCRIBE_EVENT,
    create_bufs = cv4l2.VIDIOC_CREATE_BUFS,
    prepare_buf = cv4l2.VIDIOC_PREPARE_BUF,
    g_selection = cv4l2.VIDIOC_G_SELECTION,
    s_selection = cv4l2.VIDIOC_S_SELECTION,
    decoder_cmd = cv4l2.VIDIOC_DECODER_CMD,
    try_decoder_cmd = cv4l2.VIDIOC_TRY_DECODER_CMD,
    enum_dv_timings = cv4l2.VIDIOC_ENUM_DV_TIMINGS,
    query_dv_timings = cv4l2.VIDIOC_QUERY_DV_TIMINGS,
    dv_timings_cap = cv4l2.VIDIOC_DV_TIMINGS_CAP,
    enum_freq_bands = cv4l2.VIDIOC_ENUM_FREQ_BANDS,
    dbg_g_chip_info = cv4l2.VIDIOC_DBG_G_CHIP_INFO,
    query_ext_ctrl = cv4l2.VIDIOC_QUERY_EXT_CTRL,
    subdev_querycap = cv4l2.VIDIOC_SUBDEV_QUERYCAP,
    subdev_g_fmt = cv4l2.VIDIOC_SUBDEV_G_FMT,
    subdev_s_fmt = cv4l2.VIDIOC_SUBDEV_S_FMT,
    subdev_g_frame_interval = cv4l2.VIDIOC_SUBDEV_G_FRAME_INTERVAL,
    subdev_s_frame_interval = cv4l2.VIDIOC_SUBDEV_S_FRAME_INTERVAL,
    subdev_enum_mbus_code = cv4l2.VIDIOC_SUBDEV_ENUM_MBUS_CODE,
    subdev_enum_frame_size = cv4l2.VIDIOC_SUBDEV_ENUM_FRAME_SIZE,
    subdev_enum_frame_interval = cv4l2.VIDIOC_SUBDEV_ENUM_FRAME_INTERVAL,
    subdev_g_crop = cv4l2.VIDIOC_SUBDEV_G_CROP,
    subdev_s_crop = cv4l2.VIDIOC_SUBDEV_S_CROP,
    subdev_g_selection = cv4l2.VIDIOC_SUBDEV_G_SELECTION,
    subdev_s_selection = cv4l2.VIDIOC_SUBDEV_S_SELECTION,
    subdev_g_routing = cv4l2.VIDIOC_SUBDEV_G_ROUTING,
    subdev_s_routing = cv4l2.VIDIOC_SUBDEV_S_ROUTING,
    subdev_g_client_cap = cv4l2.VIDIOC_SUBDEV_G_CLIENT_CAP,
    subdev_s_client_cap = cv4l2.VIDIOC_SUBDEV_S_CLIENT_CAP,
};

pub const PowerLineFrequency = enum(u32) {
    disabled = cv4l2.v4l2_power_line_frequency,
    _50hz = cv4l2.v4l2_power_line_frequency,
    _60hz = cv4l2.v4l2_power_line_frequency,
    auto = cv4l2.v4l2_power_line_frequency,
};

pub const Colorfx = enum(u32) {
    none = cv4l2.v4l2_colorfx,
    bw = cv4l2.v4l2_colorfx,
    sepia = cv4l2.v4l2_colorfx,
    negative = cv4l2.v4l2_colorfx,
    emboss = cv4l2.v4l2_colorfx,
    sketch = cv4l2.v4l2_colorfx,
    sky_blue = cv4l2.v4l2_colorfx,
    grass_green = cv4l2.v4l2_colorfx,
    skin_whiten = cv4l2.v4l2_colorfx,
    vivid = cv4l2.v4l2_colorfx,
    aqua = cv4l2.v4l2_colorfx,
    art_freeze = cv4l2.v4l2_colorfx,
    silhouette = cv4l2.v4l2_colorfx,
    solarization = cv4l2.v4l2_colorfx,
    antique = cv4l2.v4l2_colorfx,
    set_cbcr = cv4l2.v4l2_colorfx,
    set_rgb = cv4l2.v4l2_colorfx,
};

pub const MpegStreamType = enum(u32) {
    mpeg2_ps = cv4l2.v4l2_mpeg_stream_type,
    mpeg2_ts = cv4l2.v4l2_mpeg_stream_type,
    mpeg1_ss = cv4l2.v4l2_mpeg_stream_type,
    mpeg2_dvd = cv4l2.v4l2_mpeg_stream_type,
    mpeg1_vcd = cv4l2.v4l2_mpeg_stream_type,
    mpeg2_svcd = cv4l2.v4l2_mpeg_stream_type,
};

pub const MpegStreamVbiFmt = enum(u32) {
    none = cv4l2.v4l2_mpeg_stream_vbi_fmt,
    ivtv = cv4l2.v4l2_mpeg_stream_vbi_fmt,
};

pub const MpegAudioSamplingFreq = enum(u32) {
    _44100 = cv4l2.v4l2_mpeg_audio_sampling_freq,
    _48000 = cv4l2.v4l2_mpeg_audio_sampling_freq,
    _32000 = cv4l2.v4l2_mpeg_audio_sampling_freq,
};

pub const MpegAudioEncoding = enum(u32) {
    layer_1 = cv4l2.v4l2_mpeg_audio_encoding,
    layer_2 = cv4l2.v4l2_mpeg_audio_encoding,
    layer_3 = cv4l2.v4l2_mpeg_audio_encoding,
    aac = cv4l2.v4l2_mpeg_audio_encoding,
    ac3 = cv4l2.v4l2_mpeg_audio_encoding,
};

pub const MpegAudioL1Bitrate = enum(u32) {
    _32k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _64k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _96k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _128k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _160k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _192k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _224k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _256k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _288k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _320k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _352k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _384k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _416k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
    _448k = cv4l2.v4l2_mpeg_audio_l1_bitrate,
};

pub const MpegAudioL2Bitrate = enum(u32) {
    _32k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _48k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _56k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _64k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _80k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _96k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _112k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _128k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _160k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _192k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _224k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _256k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _320k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
    _384k = cv4l2.v4l2_mpeg_audio_l2_bitrate,
};

pub const MpegAudioL3Bitrate = enum(u32) {
    _32k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _40k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _48k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _56k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _64k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _80k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _96k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _112k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _128k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _160k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _192k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _224k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _256k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
    _320k = cv4l2.v4l2_mpeg_audio_l3_bitrate,
};

pub const MpegAudioMode = enum(u32) {
    stereo = cv4l2.v4l2_mpeg_audio_mode,
    joint_stereo = cv4l2.v4l2_mpeg_audio_mode,
    dual = cv4l2.v4l2_mpeg_audio_mode,
    mono = cv4l2.v4l2_mpeg_audio_mode,
};

pub const MpegAudioModeExtension = enum(u32) {
    bound_4 = cv4l2.v4l2_mpeg_audio_mode_extension,
    bound_8 = cv4l2.v4l2_mpeg_audio_mode_extension,
    bound_12 = cv4l2.v4l2_mpeg_audio_mode_extension,
    bound_16 = cv4l2.v4l2_mpeg_audio_mode_extension,
};

pub const MpegAudioEmphasis = enum(u32) {
    none = cv4l2.v4l2_mpeg_audio_emphasis,
    _50_div_15_us = cv4l2.v4l2_mpeg_audio_emphasis,
    ccitt_j17 = cv4l2.v4l2_mpeg_audio_emphasis,
};

pub const MpegAudioCrc = enum(u32) {
    none = cv4l2.v4l2_mpeg_audio_crc,
    crc16 = cv4l2.v4l2_mpeg_audio_crc,
};

pub const MpegAudioAc3Bitrate = enum(u32) {
    _32k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _40k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _48k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _56k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _64k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _80k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _96k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _112k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _128k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _160k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _192k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _224k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _256k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _320k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _384k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _448k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _512k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _576k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
    _640k = cv4l2.v4l2_mpeg_audio_ac3_bitrate,
};

pub const MpegAudioDecPlayback = enum(u32) {
    auto = cv4l2.v4l2_mpeg_audio_dec_playback,
    stereo = cv4l2.v4l2_mpeg_audio_dec_playback,
    left = cv4l2.v4l2_mpeg_audio_dec_playback,
    right = cv4l2.v4l2_mpeg_audio_dec_playback,
    mono = cv4l2.v4l2_mpeg_audio_dec_playback,
    swapped_stereo = cv4l2.v4l2_mpeg_audio_dec_playback,
};

pub const MpegVideoEncoding = enum(u32) {
    mpeg_1 = cv4l2.v4l2_mpeg_video_encoding,
    mpeg_2 = cv4l2.v4l2_mpeg_video_encoding,
    mpeg_4_avc = cv4l2.v4l2_mpeg_video_encoding,
};

pub const MpegVideoAspect = enum(u32) {
    _1x1 = cv4l2.v4l2_mpeg_video_aspect,
    _4x3 = cv4l2.v4l2_mpeg_video_aspect,
    _16x9 = cv4l2.v4l2_mpeg_video_aspect,
    _221x100 = cv4l2.v4l2_mpeg_video_aspect,
};

pub const MpegVideoBitrateMode = enum(u32) {
    vbr = cv4l2.v4l2_mpeg_video_bitrate_mode,
    cbr = cv4l2.v4l2_mpeg_video_bitrate_mode,
    cq = cv4l2.v4l2_mpeg_video_bitrate_mode,
};

pub const MpegVideoHeaderMode = enum(u32) {
    separate = cv4l2.v4l2_mpeg_video_header_mode,
    joined_with_1st_frame = cv4l2.v4l2_mpeg_video_header_mode,
};

pub const MpegVideoMultiSliceMode = enum(u32) {
    single = cv4l2.v4l2_mpeg_video_multi_slice_mode,
    max_mb = cv4l2.v4l2_mpeg_video_multi_slice_mode,
    max_bytes = cv4l2.v4l2_mpeg_video_multi_slice_mode,
    ice_mode_max_mb = cv4l2.v4l2_mpeg_video_multi_slice_mode,
    ice_mode_max_bytes = cv4l2.v4l2_mpeg_video_multi_slice_mode,
};

pub const MpegVideoIntraRefreshPeriodType = enum(u32) {
    random = cv4l2.v4l2_mpeg_video_intra_refresh_period_type,
    cyclic = cv4l2.v4l2_mpeg_video_intra_refresh_period_type,
};

pub const MpegVideoMpeg2Level = enum(u32) {
    low = cv4l2.v4l2_mpeg_video_mpeg2_level,
    main = cv4l2.v4l2_mpeg_video_mpeg2_level,
    high_1440 = cv4l2.v4l2_mpeg_video_mpeg2_level,
    high = cv4l2.v4l2_mpeg_video_mpeg2_level,
};

pub const MpegVideoMpeg2Profile = enum(u32) {
    simple = cv4l2.v4l2_mpeg_video_mpeg2_profile,
    main = cv4l2.v4l2_mpeg_video_mpeg2_profile,
    snr_scalable = cv4l2.v4l2_mpeg_video_mpeg2_profile,
    spatially_scalable = cv4l2.v4l2_mpeg_video_mpeg2_profile,
    high = cv4l2.v4l2_mpeg_video_mpeg2_profile,
    multiview = cv4l2.v4l2_mpeg_video_mpeg2_profile,
};

pub const MpegVideoH264EntropyMode = enum(u32) {
    cavlc = cv4l2.v4l2_mpeg_video_h264_entropy_mode,
    cabac = cv4l2.v4l2_mpeg_video_h264_entropy_mode,
};

pub const MpegVideoH264Level = enum(u32) {
    _1_0 = cv4l2.v4l2_mpeg_video_h264_level,
    _1b = cv4l2.v4l2_mpeg_video_h264_level,
    _1_1 = cv4l2.v4l2_mpeg_video_h264_level,
    _1_2 = cv4l2.v4l2_mpeg_video_h264_level,
    _1_3 = cv4l2.v4l2_mpeg_video_h264_level,
    _2_0 = cv4l2.v4l2_mpeg_video_h264_level,
    _2_1 = cv4l2.v4l2_mpeg_video_h264_level,
    _2_2 = cv4l2.v4l2_mpeg_video_h264_level,
    _3_0 = cv4l2.v4l2_mpeg_video_h264_level,
    _3_1 = cv4l2.v4l2_mpeg_video_h264_level,
    _3_2 = cv4l2.v4l2_mpeg_video_h264_level,
    _4_0 = cv4l2.v4l2_mpeg_video_h264_level,
    _4_1 = cv4l2.v4l2_mpeg_video_h264_level,
    _4_2 = cv4l2.v4l2_mpeg_video_h264_level,
    _5_0 = cv4l2.v4l2_mpeg_video_h264_level,
    _5_1 = cv4l2.v4l2_mpeg_video_h264_level,
    _5_2 = cv4l2.v4l2_mpeg_video_h264_level,
    _6_0 = cv4l2.v4l2_mpeg_video_h264_level,
    _6_1 = cv4l2.v4l2_mpeg_video_h264_level,
    _6_2 = cv4l2.v4l2_mpeg_video_h264_level,
};

pub const MpegVideoH264LoopFilterMode = enum(u32) {
    enabled = cv4l2.v4l2_mpeg_video_h264_loop_filter_mode,
    disabled = cv4l2.v4l2_mpeg_video_h264_loop_filter_mode,
    disabled_at_slice_boundary = cv4l2.v4l2_mpeg_video_h264_loop_filter_mode,
};

pub const MpegVideoH264Profile = enum(u32) {
    baseline = cv4l2.v4l2_mpeg_video_h264_profile,
    constrained_baseline = cv4l2.v4l2_mpeg_video_h264_profile,
    main = cv4l2.v4l2_mpeg_video_h264_profile,
    extended = cv4l2.v4l2_mpeg_video_h264_profile,
    high = cv4l2.v4l2_mpeg_video_h264_profile,
    high_10 = cv4l2.v4l2_mpeg_video_h264_profile,
    high_422 = cv4l2.v4l2_mpeg_video_h264_profile,
    high_444_predictive = cv4l2.v4l2_mpeg_video_h264_profile,
    high_10_intra = cv4l2.v4l2_mpeg_video_h264_profile,
    high_422_intra = cv4l2.v4l2_mpeg_video_h264_profile,
    high_444_intra = cv4l2.v4l2_mpeg_video_h264_profile,
    cavlc_444_intra = cv4l2.v4l2_mpeg_video_h264_profile,
    scalable_baseline = cv4l2.v4l2_mpeg_video_h264_profile,
    scalable_high = cv4l2.v4l2_mpeg_video_h264_profile,
    scalable_high_intra = cv4l2.v4l2_mpeg_video_h264_profile,
    stereo_high = cv4l2.v4l2_mpeg_video_h264_profile,
    multiview_high = cv4l2.v4l2_mpeg_video_h264_profile,
    constrained_high = cv4l2.v4l2_mpeg_video_h264_profile,
};

pub const MpegVideoH264VuiSarIdc = enum(u32) {
    unspecified = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _1x1 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _12x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _10x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _16x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _40x33 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _24x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _20x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _32x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _80x33 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _18x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _15x11 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _64x33 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _160x99 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _4x3 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _3x2 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    _2x1 = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
    extended = cv4l2.v4l2_mpeg_video_h264_vui_sar_idc,
};

pub const MpegVideoH264SeiFpArrangementType = enum(u32) {
    checkerboard = cv4l2.v4l2_mpeg_video_h264_sei_fp_arrangement_type,
    column = cv4l2.v4l2_mpeg_video_h264_sei_fp_arrangement_type,
    row = cv4l2.v4l2_mpeg_video_h264_sei_fp_arrangement_type,
    side_by_side = cv4l2.v4l2_mpeg_video_h264_sei_fp_arrangement_type,
    top_bottom = cv4l2.v4l2_mpeg_video_h264_sei_fp_arrangement_type,
    temporal = cv4l2.v4l2_mpeg_video_h264_sei_fp_arrangement_type,
};

pub const MpegVideoH264FmoMapType = enum(u32) {
    interleaved_slices = cv4l2.v4l2_mpeg_video_h264_fmo_map_type,
    scattered_slices = cv4l2.v4l2_mpeg_video_h264_fmo_map_type,
    foreground_with_left_over = cv4l2.v4l2_mpeg_video_h264_fmo_map_type,
    box_out = cv4l2.v4l2_mpeg_video_h264_fmo_map_type,
    raster_scan = cv4l2.v4l2_mpeg_video_h264_fmo_map_type,
    wipe_scan = cv4l2.v4l2_mpeg_video_h264_fmo_map_type,
    explicit = cv4l2.v4l2_mpeg_video_h264_fmo_map_type,
};

pub const MpegVideoH264FmoChangeDir = enum(u32) {
    right = cv4l2.v4l2_mpeg_video_h264_fmo_change_dir,
    left = cv4l2.v4l2_mpeg_video_h264_fmo_change_dir,
};

pub const MpegVideoH264HierarchicalCodingType = enum(u32) {
    b = cv4l2.v4l2_mpeg_video_h264_hierarchical_coding_type,
    p = cv4l2.v4l2_mpeg_video_h264_hierarchical_coding_type,
};

pub const MpegVideoMpeg4Level = enum(u32) {
    _0 = cv4l2.v4l2_mpeg_video_mpeg4_level,
    _0b = cv4l2.v4l2_mpeg_video_mpeg4_level,
    _1 = cv4l2.v4l2_mpeg_video_mpeg4_level,
    _2 = cv4l2.v4l2_mpeg_video_mpeg4_level,
    _3 = cv4l2.v4l2_mpeg_video_mpeg4_level,
    _3b = cv4l2.v4l2_mpeg_video_mpeg4_level,
    _4 = cv4l2.v4l2_mpeg_video_mpeg4_level,
    _5 = cv4l2.v4l2_mpeg_video_mpeg4_level,
};

pub const MpegVideoMpeg4Profile = enum(u32) {
    simple = cv4l2.v4l2_mpeg_video_mpeg4_profile,
    advanced_simple = cv4l2.v4l2_mpeg_video_mpeg4_profile,
    core = cv4l2.v4l2_mpeg_video_mpeg4_profile,
    simple_scalable = cv4l2.v4l2_mpeg_video_mpeg4_profile,
    advanced_coding_efficiency = cv4l2.v4l2_mpeg_video_mpeg4_profile,
};

pub const Vp8NumPartitions = enum(u32) {
    _1_partition = cv4l2.v4l2_vp8_num_partitions,
    _2_partitions = cv4l2.v4l2_vp8_num_partitions,
    _4_partitions = cv4l2.v4l2_vp8_num_partitions,
    _8_partitions = cv4l2.v4l2_vp8_num_partitions,
};

pub const Vp8NumRefFrames = enum(u32) {
    _1_ref_frame = cv4l2.v4l2_vp8_num_ref_frames,
    _2_ref_frame = cv4l2.v4l2_vp8_num_ref_frames,
    _3_ref_frame = cv4l2.v4l2_vp8_num_ref_frames,
};

pub const Vp8GoldenFrameSel = enum(u32) {
    prev = cv4l2.v4l2_vp8_golden_frame_sel,
    ref_period = cv4l2.v4l2_vp8_golden_frame_sel,
};

pub const MpegVideoVp8Profile = enum(u32) {
    _0 = cv4l2.v4l2_mpeg_video_vp8_profile,
    _1 = cv4l2.v4l2_mpeg_video_vp8_profile,
    _2 = cv4l2.v4l2_mpeg_video_vp8_profile,
    _3 = cv4l2.v4l2_mpeg_video_vp8_profile,
};

pub const MpegVideoVp9Profile = enum(u32) {
    _0 = cv4l2.v4l2_mpeg_video_vp9_profile,
    _1 = cv4l2.v4l2_mpeg_video_vp9_profile,
    _2 = cv4l2.v4l2_mpeg_video_vp9_profile,
    _3 = cv4l2.v4l2_mpeg_video_vp9_profile,
};

pub const MpegVideoVp9Level = enum(u32) {
    _1_0 = cv4l2.v4l2_mpeg_video_vp9_level,
    _1_1 = cv4l2.v4l2_mpeg_video_vp9_level,
    _2_0 = cv4l2.v4l2_mpeg_video_vp9_level,
    _2_1 = cv4l2.v4l2_mpeg_video_vp9_level,
    _3_0 = cv4l2.v4l2_mpeg_video_vp9_level,
    _3_1 = cv4l2.v4l2_mpeg_video_vp9_level,
    _4_0 = cv4l2.v4l2_mpeg_video_vp9_level,
    _4_1 = cv4l2.v4l2_mpeg_video_vp9_level,
    _5_0 = cv4l2.v4l2_mpeg_video_vp9_level,
    _5_1 = cv4l2.v4l2_mpeg_video_vp9_level,
    _5_2 = cv4l2.v4l2_mpeg_video_vp9_level,
    _6_0 = cv4l2.v4l2_mpeg_video_vp9_level,
    _6_1 = cv4l2.v4l2_mpeg_video_vp9_level,
    _6_2 = cv4l2.v4l2_mpeg_video_vp9_level,
};

pub const MpegVideoHevcHierCodingType = enum(u32) {
    b = cv4l2.v4l2_mpeg_video_hevc_hier_coding_type,
    p = cv4l2.v4l2_mpeg_video_hevc_hier_coding_type,
};

pub const MpegVideoHevcProfile = enum(u32) {
    main = cv4l2.v4l2_mpeg_video_hevc_profile,
    main_still_picture = cv4l2.v4l2_mpeg_video_hevc_profile,
    main_10 = cv4l2.v4l2_mpeg_video_hevc_profile,
};

pub const MpegVideoHevcLevel = enum(u32) {
    _1 = cv4l2.v4l2_mpeg_video_hevc_level,
    _2 = cv4l2.v4l2_mpeg_video_hevc_level,
    _2_1 = cv4l2.v4l2_mpeg_video_hevc_level,
    _3 = cv4l2.v4l2_mpeg_video_hevc_level,
    _3_1 = cv4l2.v4l2_mpeg_video_hevc_level,
    _4 = cv4l2.v4l2_mpeg_video_hevc_level,
    _4_1 = cv4l2.v4l2_mpeg_video_hevc_level,
    _5 = cv4l2.v4l2_mpeg_video_hevc_level,
    _5_1 = cv4l2.v4l2_mpeg_video_hevc_level,
    _5_2 = cv4l2.v4l2_mpeg_video_hevc_level,
    _6 = cv4l2.v4l2_mpeg_video_hevc_level,
    _6_1 = cv4l2.v4l2_mpeg_video_hevc_level,
    _6_2 = cv4l2.v4l2_mpeg_video_hevc_level,
};

pub const MpegVideoHevcTier = enum(u32) {
    main = cv4l2.v4l2_mpeg_video_hevc_tier,
    high = cv4l2.v4l2_mpeg_video_hevc_tier,
};

pub const CidMpegVideoHevcLoopFilterMode = enum(u32) {
    disabled = cv4l2.v4l2_cid_mpeg_video_hevc_loop_filter_mode,
    enabled = cv4l2.v4l2_cid_mpeg_video_hevc_loop_filter_mode,
    disabled_at_slice_boundary = cv4l2.v4l2_cid_mpeg_video_hevc_loop_filter_mode,
};

pub const CidMpegVideoHevcRefreshType = enum(u32) {
    none = cv4l2.v4l2_cid_mpeg_video_hevc_refresh_type,
    cra = cv4l2.v4l2_cid_mpeg_video_hevc_refresh_type,
    idr = cv4l2.v4l2_cid_mpeg_video_hevc_refresh_type,
};

pub const CidMpegVideoHevcSizeOfLengthField = enum(u32) {
    _0 = cv4l2.v4l2_cid_mpeg_video_hevc_size_of_length_field,
    _1 = cv4l2.v4l2_cid_mpeg_video_hevc_size_of_length_field,
    _2 = cv4l2.v4l2_cid_mpeg_video_hevc_size_of_length_field,
    _4 = cv4l2.v4l2_cid_mpeg_video_hevc_size_of_length_field,
};

pub const MpegVideoFrameSkipMode = enum(u32) {
    disabled = cv4l2.v4l2_mpeg_video_frame_skip_mode,
    level_limit = cv4l2.v4l2_mpeg_video_frame_skip_mode,
    buf_limit = cv4l2.v4l2_mpeg_video_frame_skip_mode,
};

pub const MpegVideoAv1Profile = enum(u32) {
    main = cv4l2.v4l2_mpeg_video_av1_profile,
    high = cv4l2.v4l2_mpeg_video_av1_profile,
    professional = cv4l2.v4l2_mpeg_video_av1_profile,
};

pub const MpegVideoAv1Level = enum(u32) {
    _2_0 = cv4l2.v4l2_mpeg_video_av1_level,
    _2_1 = cv4l2.v4l2_mpeg_video_av1_level,
    _2_2 = cv4l2.v4l2_mpeg_video_av1_level,
    _2_3 = cv4l2.v4l2_mpeg_video_av1_level,
    _3_0 = cv4l2.v4l2_mpeg_video_av1_level,
    _3_1 = cv4l2.v4l2_mpeg_video_av1_level,
    _3_2 = cv4l2.v4l2_mpeg_video_av1_level,
    _3_3 = cv4l2.v4l2_mpeg_video_av1_level,
    _4_0 = cv4l2.v4l2_mpeg_video_av1_level,
    _4_1 = cv4l2.v4l2_mpeg_video_av1_level,
    _4_2 = cv4l2.v4l2_mpeg_video_av1_level,
    _4_3 = cv4l2.v4l2_mpeg_video_av1_level,
    _5_0 = cv4l2.v4l2_mpeg_video_av1_level,
    _5_1 = cv4l2.v4l2_mpeg_video_av1_level,
    _5_2 = cv4l2.v4l2_mpeg_video_av1_level,
    _5_3 = cv4l2.v4l2_mpeg_video_av1_level,
    _6_0 = cv4l2.v4l2_mpeg_video_av1_level,
    _6_1 = cv4l2.v4l2_mpeg_video_av1_level,
    _6_2 = cv4l2.v4l2_mpeg_video_av1_level,
    _6_3 = cv4l2.v4l2_mpeg_video_av1_level,
    _7_0 = cv4l2.v4l2_mpeg_video_av1_level,
    _7_1 = cv4l2.v4l2_mpeg_video_av1_level,
    _7_2 = cv4l2.v4l2_mpeg_video_av1_level,
    _7_3 = cv4l2.v4l2_mpeg_video_av1_level,
};

pub const MpegCx2341xVideoSpatialFilterMode = enum(u32) {
    manual = cv4l2.v4l2_mpeg_cx2341x_video_spatial_filter_mode,
    auto = cv4l2.v4l2_mpeg_cx2341x_video_spatial_filter_mode,
};

pub const MpegCx2341xVideoLumaSpatialFilterType = enum(u32) {
    off = cv4l2.v4l2_mpeg_cx2341x_video_luma_spatial_filter_type,
    _1d_hor = cv4l2.v4l2_mpeg_cx2341x_video_luma_spatial_filter_type,
    _1d_vert = cv4l2.v4l2_mpeg_cx2341x_video_luma_spatial_filter_type,
    _2d_hv_separable = cv4l2.v4l2_mpeg_cx2341x_video_luma_spatial_filter_type,
    _2d_sym_non_separable = cv4l2.v4l2_mpeg_cx2341x_video_luma_spatial_filter_type,
};

pub const MpegCx2341xVideoChromaSpatialFilterType = enum(u32) {
    off = cv4l2.v4l2_mpeg_cx2341x_video_chroma_spatial_filter_type,
    _1d_hor = cv4l2.v4l2_mpeg_cx2341x_video_chroma_spatial_filter_type,
};

pub const MpegCx2341xVideoTemporalFilterMode = enum(u32) {
    manual = cv4l2.v4l2_mpeg_cx2341x_video_temporal_filter_mode,
    auto = cv4l2.v4l2_mpeg_cx2341x_video_temporal_filter_mode,
};

pub const MpegCx2341xVideoMedianFilterType = enum(u32) {
    off = cv4l2.v4l2_mpeg_cx2341x_video_median_filter_type,
    hor = cv4l2.v4l2_mpeg_cx2341x_video_median_filter_type,
    vert = cv4l2.v4l2_mpeg_cx2341x_video_median_filter_type,
    hor_vert = cv4l2.v4l2_mpeg_cx2341x_video_median_filter_type,
    diag = cv4l2.v4l2_mpeg_cx2341x_video_median_filter_type,
};

pub const MpegMfc51VideoFrameSkipMode = enum(u32) {
    disabled = cv4l2.v4l2_mpeg_mfc51_video_frame_skip_mode,
    level_limit = cv4l2.v4l2_mpeg_mfc51_video_frame_skip_mode,
    buf_limit = cv4l2.v4l2_mpeg_mfc51_video_frame_skip_mode,
};

pub const MpegMfc51VideoForceFrameType = enum(u32) {
    disabled = cv4l2.v4l2_mpeg_mfc51_video_force_frame_type,
    i_frame = cv4l2.v4l2_mpeg_mfc51_video_force_frame_type,
    not_coded = cv4l2.v4l2_mpeg_mfc51_video_force_frame_type,
};

pub const ExposureAutoType = enum(u32) {
    auto = cv4l2.v4l2_exposure_auto_type,
    manual = cv4l2.v4l2_exposure_auto_type,
    shutter_priority = cv4l2.v4l2_exposure_auto_type,
    aperture_priority = cv4l2.v4l2_exposure_auto_type,
};

pub const AutoNPresetWhiteBalance = enum(u32) {
    manual = cv4l2.v4l2_auto_n_preset_white_balance,
    auto = cv4l2.v4l2_auto_n_preset_white_balance,
    incandescent = cv4l2.v4l2_auto_n_preset_white_balance,
    fluorescent = cv4l2.v4l2_auto_n_preset_white_balance,
    fluorescent_h = cv4l2.v4l2_auto_n_preset_white_balance,
    horizon = cv4l2.v4l2_auto_n_preset_white_balance,
    daylight = cv4l2.v4l2_auto_n_preset_white_balance,
    flash = cv4l2.v4l2_auto_n_preset_white_balance,
    cloudy = cv4l2.v4l2_auto_n_preset_white_balance,
    shade = cv4l2.v4l2_auto_n_preset_white_balance,
};

pub const IsoSensitivityAutoType = enum(u32) {
    manual = cv4l2.v4l2_iso_sensitivity_auto_type,
    auto = cv4l2.v4l2_iso_sensitivity_auto_type,
};

pub const ExposureMetering = enum(u32) {
    average = cv4l2.v4l2_exposure_metering,
    center_weighted = cv4l2.v4l2_exposure_metering,
    spot = cv4l2.v4l2_exposure_metering,
    matrix = cv4l2.v4l2_exposure_metering,
};

pub const SceneMode = enum(u32) {
    none = cv4l2.v4l2_scene_mode,
    backlight = cv4l2.v4l2_scene_mode,
    beach_snow = cv4l2.v4l2_scene_mode,
    candle_light = cv4l2.v4l2_scene_mode,
    dawn_dusk = cv4l2.v4l2_scene_mode,
    fall_colors = cv4l2.v4l2_scene_mode,
    fireworks = cv4l2.v4l2_scene_mode,
    landscape = cv4l2.v4l2_scene_mode,
    night = cv4l2.v4l2_scene_mode,
    party_indoor = cv4l2.v4l2_scene_mode,
    portrait = cv4l2.v4l2_scene_mode,
    sports = cv4l2.v4l2_scene_mode,
    sunset = cv4l2.v4l2_scene_mode,
    text = cv4l2.v4l2_scene_mode,
};

pub const AutoFocusRange = enum(u32) {
    auto = cv4l2.v4l2_auto_focus_range,
    normal = cv4l2.v4l2_auto_focus_range,
    macro = cv4l2.v4l2_auto_focus_range,
    infinity = cv4l2.v4l2_auto_focus_range,
};

pub const Preemphasis = enum(u32) {
    disabled = cv4l2.v4l2_preemphasis,
    _50_us = cv4l2.v4l2_preemphasis,
    _75_us = cv4l2.v4l2_preemphasis,
};

pub const FlashLedMode = enum(u32) {
    none = cv4l2.v4l2_flash_led_mode,
    flash = cv4l2.v4l2_flash_led_mode,
    torch = cv4l2.v4l2_flash_led_mode,
};

pub const FlashStrobeSource = enum(u32) {
    software = cv4l2.v4l2_flash_strobe_source,
    external = cv4l2.v4l2_flash_strobe_source,
};

pub const JpegChromaSubsampling = enum(u32) {
    _444 = cv4l2.v4l2_jpeg_chroma_subsampling,
    _422 = cv4l2.v4l2_jpeg_chroma_subsampling,
    _420 = cv4l2.v4l2_jpeg_chroma_subsampling,
    _411 = cv4l2.v4l2_jpeg_chroma_subsampling,
    _410 = cv4l2.v4l2_jpeg_chroma_subsampling,
    gray = cv4l2.v4l2_jpeg_chroma_subsampling,
};

pub const DvTxMode = enum(u32) {
    dvi_d = cv4l2.v4l2_dv_tx_mode,
    hdmi = cv4l2.v4l2_dv_tx_mode,
};

pub const DvRgbRange = enum(u32) {
    auto = cv4l2.v4l2_dv_rgb_range,
    limited = cv4l2.v4l2_dv_rgb_range,
    full = cv4l2.v4l2_dv_rgb_range,
};

pub const DvItContentType = enum(u32) {
    graphics = cv4l2.v4l2_dv_it_content_type,
    photo = cv4l2.v4l2_dv_it_content_type,
    cinema = cv4l2.v4l2_dv_it_content_type,
    game = cv4l2.v4l2_dv_it_content_type,
    no_itc = cv4l2.v4l2_dv_it_content_type,
};

pub const Deemphasis = enum(u32) {
    disabled = cv4l2.v4l2_deemphasis,
    _50_us = cv4l2.v4l2_deemphasis,
    _75_us = cv4l2.v4l2_deemphasis,
};

pub const DetectMdMode = enum(u32) {
    disabled = cv4l2.v4l2_detect_md_mode,
    global = cv4l2.v4l2_detect_md_mode,
    threshold_grid = cv4l2.v4l2_detect_md_mode,
    region_grid = cv4l2.v4l2_detect_md_mode,
};

pub const StatelessH264DecodeMode = enum(u32) {
    slice_based = cv4l2.v4l2_stateless_h264_decode_mode,
    frame_based = cv4l2.v4l2_stateless_h264_decode_mode,
};

pub const StatelessH264StartCode = enum(u32) {
    none = cv4l2.v4l2_stateless_h264_start_code,
    annex_b = cv4l2.v4l2_stateless_h264_start_code,
};

pub const StatelessHevcDecodeMode = enum(u32) {
    slice_based = cv4l2.v4l2_stateless_hevc_decode_mode,
    frame_based = cv4l2.v4l2_stateless_hevc_decode_mode,
};

pub const StatelessHevcStartCode = enum(u32) {
    none = cv4l2.v4l2_stateless_hevc_start_code,
    annex_b = cv4l2.v4l2_stateless_hevc_start_code,
};

pub const Av1WarpModel = enum(u32) {
    identity = cv4l2.v4l2_av1_warp_model,
    translation = cv4l2.v4l2_av1_warp_model,
    rotzoom = cv4l2.v4l2_av1_warp_model,
    affine = cv4l2.v4l2_av1_warp_model,
};

pub const Av1ReferenceFrame = enum(u32) {
    intra_frame = cv4l2.v4l2_av1_reference_frame,
    last_frame = cv4l2.v4l2_av1_reference_frame,
    last2_frame = cv4l2.v4l2_av1_reference_frame,
    last3_frame = cv4l2.v4l2_av1_reference_frame,
    golden_frame = cv4l2.v4l2_av1_reference_frame,
    bwdref_frame = cv4l2.v4l2_av1_reference_frame,
    altref2_frame = cv4l2.v4l2_av1_reference_frame,
    altref_frame = cv4l2.v4l2_av1_reference_frame,
};

pub const Av1FrameRestorationType = enum(u32) {
    none = cv4l2.v4l2_av1_frame_restoration_type,
    wiener = cv4l2.v4l2_av1_frame_restoration_type,
    sgrproj = cv4l2.v4l2_av1_frame_restoration_type,
    switchable = cv4l2.v4l2_av1_frame_restoration_type,
};

pub const Av1SegmentFeature = enum(u32) {
    alt_q = cv4l2.v4l2_av1_segment_feature,
    alt_lf_y_v = cv4l2.v4l2_av1_segment_feature,
    ref_frame = cv4l2.v4l2_av1_segment_feature,
    ref_skip = cv4l2.v4l2_av1_segment_feature,
    ref_globalmv = cv4l2.v4l2_av1_segment_feature,
    max = cv4l2.v4l2_av1_segment_feature,
};

pub const Av1FrameType = enum(u32) {
    key_frame = cv4l2.v4l2_av1_frame_type,
    inter_frame = cv4l2.v4l2_av1_frame_type,
    intra_only_frame = cv4l2.v4l2_av1_frame_type,
    switch_frame = cv4l2.v4l2_av1_frame_type,
};

pub const Av1InterpolationFilter = enum(u32) {
    eighttap = cv4l2.v4l2_av1_interpolation_filter,
    eighttap_smooth = cv4l2.v4l2_av1_interpolation_filter,
    eighttap_sharp = cv4l2.v4l2_av1_interpolation_filter,
    bilinear = cv4l2.v4l2_av1_interpolation_filter,
    switchable = cv4l2.v4l2_av1_interpolation_filter,
};

pub const Av1TxMode = enum(u32) {
    only_4x4 = cv4l2.v4l2_av1_tx_mode,
    largest = cv4l2.v4l2_av1_tx_mode,
    select = cv4l2.v4l2_av1_tx_mode,
};

pub const Field = enum(u32) {
    any = cv4l2.v4l2_field,
    none = cv4l2.v4l2_field,
    top = cv4l2.v4l2_field,
    bottom = cv4l2.v4l2_field,
    interlaced = cv4l2.v4l2_field,
    seq_tb = cv4l2.v4l2_field,
    seq_bt = cv4l2.v4l2_field,
    alternate = cv4l2.v4l2_field,
    interlaced_tb = cv4l2.v4l2_field,
    interlaced_bt = cv4l2.v4l2_field,
};

pub const BufType = enum(u32) {
    video_capture = cv4l2.v4l2_buf_type,
    video_output = cv4l2.v4l2_buf_type,
    video_overlay = cv4l2.v4l2_buf_type,
    vbi_capture = cv4l2.v4l2_buf_type,
    vbi_output = cv4l2.v4l2_buf_type,
    sliced_vbi_capture = cv4l2.v4l2_buf_type,
    sliced_vbi_output = cv4l2.v4l2_buf_type,
    video_output_overlay = cv4l2.v4l2_buf_type,
    video_capture_mplane = cv4l2.v4l2_buf_type,
    video_output_mplane = cv4l2.v4l2_buf_type,
    sdr_capture = cv4l2.v4l2_buf_type,
    sdr_output = cv4l2.v4l2_buf_type,
    meta_capture = cv4l2.v4l2_buf_type,
    meta_output = cv4l2.v4l2_buf_type,
    private = cv4l2.v4l2_buf_type,
};

pub const TunerType = enum(u32) {
    radio = cv4l2.v4l2_tuner_type,
    analog_tv = cv4l2.v4l2_tuner_type,
    digital_tv = cv4l2.v4l2_tuner_type,
    sdr = cv4l2.v4l2_tuner_type,
    rf = cv4l2.v4l2_tuner_type,
};

pub const Memory = enum(u32) {
    mmap = cv4l2.v4l2_memory,
    userptr = cv4l2.v4l2_memory,
    overlay = cv4l2.v4l2_memory,
    dmabuf = cv4l2.v4l2_memory,
};

pub const Colorspace = enum(u32) {
    default = cv4l2.v4l2_colorspace,
    smpte170m = cv4l2.v4l2_colorspace,
    smpte240m = cv4l2.v4l2_colorspace,
    rec709 = cv4l2.v4l2_colorspace,
    bt878 = cv4l2.v4l2_colorspace,
    _470_system_m = cv4l2.v4l2_colorspace,
    _470_system_bg = cv4l2.v4l2_colorspace,
    jpeg = cv4l2.v4l2_colorspace,
    srgb = cv4l2.v4l2_colorspace,
    oprgb = cv4l2.v4l2_colorspace,
    bt2020 = cv4l2.v4l2_colorspace,
    raw = cv4l2.v4l2_colorspace,
    dci_p3 = cv4l2.v4l2_colorspace,
};

pub const XferFunc = enum(u32) {
    default = cv4l2.v4l2_xfer_func,
    _709 = cv4l2.v4l2_xfer_func,
    srgb = cv4l2.v4l2_xfer_func,
    oprgb = cv4l2.v4l2_xfer_func,
    smpte240m = cv4l2.v4l2_xfer_func,
    none = cv4l2.v4l2_xfer_func,
    dci_p3 = cv4l2.v4l2_xfer_func,
    smpte2084 = cv4l2.v4l2_xfer_func,
};

pub const YcbcrEncoding = enum(u32) {
    default = cv4l2.v4l2_ycbcr_encoding,
    _601 = cv4l2.v4l2_ycbcr_encoding,
    _709 = cv4l2.v4l2_ycbcr_encoding,
    xv601 = cv4l2.v4l2_ycbcr_encoding,
    xv709 = cv4l2.v4l2_ycbcr_encoding,
    sycc = cv4l2.v4l2_ycbcr_encoding,
    bt2020 = cv4l2.v4l2_ycbcr_encoding,
    bt2020_const_lum = cv4l2.v4l2_ycbcr_encoding,
    smpte240m = cv4l2.v4l2_ycbcr_encoding,
};

pub const HsvEncoding = enum(u32) {
    _180 = cv4l2.v4l2_hsv_encoding,
    _256 = cv4l2.v4l2_hsv_encoding,
};

pub const Quantization = enum(u32) {
    default = cv4l2.v4l2_quantization,
    full_range = cv4l2.v4l2_quantization,
    lim_range = cv4l2.v4l2_quantization,
};

pub const Priority = enum(u32) {
    unset = cv4l2.v4l2_priority,
    background = cv4l2.v4l2_priority,
    interactive = cv4l2.v4l2_priority,
    record = cv4l2.v4l2_priority,
    default = cv4l2.v4l2_priority,
};

pub const Frmsizetypes = enum(u32) {
    discrete = cv4l2.v4l2_frmsizetypes,
    continuous = cv4l2.v4l2_frmsizetypes,
    stepwise = cv4l2.v4l2_frmsizetypes,
};

pub const Frmivaltypes = enum(u32) {
    discrete = cv4l2.v4l2_frmivaltypes,
    continuous = cv4l2.v4l2_frmivaltypes,
    stepwise = cv4l2.v4l2_frmivaltypes,
};

pub const CtrlType = enum(u32) {
    integer = cv4l2.v4l2_ctrl_type,
    boolean = cv4l2.v4l2_ctrl_type,
    menu = cv4l2.v4l2_ctrl_type,
    button = cv4l2.v4l2_ctrl_type,
    integer64 = cv4l2.v4l2_ctrl_type,
    ctrl_class = cv4l2.v4l2_ctrl_type,
    string = cv4l2.v4l2_ctrl_type,
    bitmask = cv4l2.v4l2_ctrl_type,
    integer_menu = cv4l2.v4l2_ctrl_type,
    compound_types = cv4l2.v4l2_ctrl_type,
    u8 = cv4l2.v4l2_ctrl_type,
    u16 = cv4l2.v4l2_ctrl_type,
    u32 = cv4l2.v4l2_ctrl_type,
    area = cv4l2.v4l2_ctrl_type,
    hdr10_cll_info = cv4l2.v4l2_ctrl_type,
    hdr10_mastering_display = cv4l2.v4l2_ctrl_type,
    h264_sps = cv4l2.v4l2_ctrl_type,
    h264_pps = cv4l2.v4l2_ctrl_type,
    h264_scaling_matrix = cv4l2.v4l2_ctrl_type,
    h264_slice_params = cv4l2.v4l2_ctrl_type,
    h264_decode_params = cv4l2.v4l2_ctrl_type,
    h264_pred_weights = cv4l2.v4l2_ctrl_type,
    fwht_params = cv4l2.v4l2_ctrl_type,
    vp8_frame = cv4l2.v4l2_ctrl_type,
    mpeg2_quantisation = cv4l2.v4l2_ctrl_type,
    mpeg2_sequence = cv4l2.v4l2_ctrl_type,
    mpeg2_picture = cv4l2.v4l2_ctrl_type,
    vp9_compressed_hdr = cv4l2.v4l2_ctrl_type,
    vp9_frame = cv4l2.v4l2_ctrl_type,
    hevc_sps = cv4l2.v4l2_ctrl_type,
    hevc_pps = cv4l2.v4l2_ctrl_type,
    hevc_slice_params = cv4l2.v4l2_ctrl_type,
    hevc_scaling_matrix = cv4l2.v4l2_ctrl_type,
    hevc_decode_params = cv4l2.v4l2_ctrl_type,
    av1_sequence = cv4l2.v4l2_ctrl_type,
    av1_tile_group_entry = cv4l2.v4l2_ctrl_type,
    av1_frame = cv4l2.v4l2_ctrl_type,
    av1_film_grain = cv4l2.v4l2_ctrl_type,
};

pub const MbusPixelcode = enum(u32) {
    fixed = cv4l2.v4l2_mbus_pixelcode,
    rgb444_2x8_padhi_be = cv4l2.v4l2_mbus_pixelcode,
    rgb444_2x8_padhi_le = cv4l2.v4l2_mbus_pixelcode,
    rgb555_2x8_padhi_be = cv4l2.v4l2_mbus_pixelcode,
    rgb555_2x8_padhi_le = cv4l2.v4l2_mbus_pixelcode,
    bgr565_2x8_be = cv4l2.v4l2_mbus_pixelcode,
    bgr565_2x8_le = cv4l2.v4l2_mbus_pixelcode,
    rgb565_2x8_be = cv4l2.v4l2_mbus_pixelcode,
    rgb565_2x8_le = cv4l2.v4l2_mbus_pixelcode,
    rgb666_1x18 = cv4l2.v4l2_mbus_pixelcode,
    rgb888_1x24 = cv4l2.v4l2_mbus_pixelcode,
    rgb888_2x12_be = cv4l2.v4l2_mbus_pixelcode,
    rgb888_2x12_le = cv4l2.v4l2_mbus_pixelcode,
    argb8888_1x32 = cv4l2.v4l2_mbus_pixelcode,
    y8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    uv8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    uyvy8_1_5x8 = cv4l2.v4l2_mbus_pixelcode,
    vyuy8_1_5x8 = cv4l2.v4l2_mbus_pixelcode,
    yuyv8_1_5x8 = cv4l2.v4l2_mbus_pixelcode,
    yvyu8_1_5x8 = cv4l2.v4l2_mbus_pixelcode,
    uyvy8_2x8 = cv4l2.v4l2_mbus_pixelcode,
    vyuy8_2x8 = cv4l2.v4l2_mbus_pixelcode,
    yuyv8_2x8 = cv4l2.v4l2_mbus_pixelcode,
    yvyu8_2x8 = cv4l2.v4l2_mbus_pixelcode,
    y10_1x10 = cv4l2.v4l2_mbus_pixelcode,
    uyvy10_2x10 = cv4l2.v4l2_mbus_pixelcode,
    vyuy10_2x10 = cv4l2.v4l2_mbus_pixelcode,
    yuyv10_2x10 = cv4l2.v4l2_mbus_pixelcode,
    yvyu10_2x10 = cv4l2.v4l2_mbus_pixelcode,
    y12_1x12 = cv4l2.v4l2_mbus_pixelcode,
    uyvy8_1x16 = cv4l2.v4l2_mbus_pixelcode,
    vyuy8_1x16 = cv4l2.v4l2_mbus_pixelcode,
    yuyv8_1x16 = cv4l2.v4l2_mbus_pixelcode,
    yvyu8_1x16 = cv4l2.v4l2_mbus_pixelcode,
    ydyuydyv8_1x16 = cv4l2.v4l2_mbus_pixelcode,
    uyvy10_1x20 = cv4l2.v4l2_mbus_pixelcode,
    vyuy10_1x20 = cv4l2.v4l2_mbus_pixelcode,
    yuyv10_1x20 = cv4l2.v4l2_mbus_pixelcode,
    yvyu10_1x20 = cv4l2.v4l2_mbus_pixelcode,
    yuv10_1x30 = cv4l2.v4l2_mbus_pixelcode,
    ayuv8_1x32 = cv4l2.v4l2_mbus_pixelcode,
    uyvy12_2x12 = cv4l2.v4l2_mbus_pixelcode,
    vyuy12_2x12 = cv4l2.v4l2_mbus_pixelcode,
    yuyv12_2x12 = cv4l2.v4l2_mbus_pixelcode,
    yvyu12_2x12 = cv4l2.v4l2_mbus_pixelcode,
    uyvy12_1x24 = cv4l2.v4l2_mbus_pixelcode,
    vyuy12_1x24 = cv4l2.v4l2_mbus_pixelcode,
    yuyv12_1x24 = cv4l2.v4l2_mbus_pixelcode,
    yvyu12_1x24 = cv4l2.v4l2_mbus_pixelcode,
    sbggr8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sgbrg8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sgrbg8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    srggb8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sbggr10_alaw8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sgbrg10_alaw8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sgrbg10_alaw8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    srggb10_alaw8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sbggr10_dpcm8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sgbrg10_dpcm8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sgrbg10_dpcm8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    srggb10_dpcm8_1x8 = cv4l2.v4l2_mbus_pixelcode,
    sbggr10_2x8_padhi_be = cv4l2.v4l2_mbus_pixelcode,
    sbggr10_2x8_padhi_le = cv4l2.v4l2_mbus_pixelcode,
    sbggr10_2x8_padlo_be = cv4l2.v4l2_mbus_pixelcode,
    sbggr10_2x8_padlo_le = cv4l2.v4l2_mbus_pixelcode,
    sbggr10_1x10 = cv4l2.v4l2_mbus_pixelcode,
    sgbrg10_1x10 = cv4l2.v4l2_mbus_pixelcode,
    sgrbg10_1x10 = cv4l2.v4l2_mbus_pixelcode,
    srggb10_1x10 = cv4l2.v4l2_mbus_pixelcode,
    sbggr12_1x12 = cv4l2.v4l2_mbus_pixelcode,
    sgbrg12_1x12 = cv4l2.v4l2_mbus_pixelcode,
    sgrbg12_1x12 = cv4l2.v4l2_mbus_pixelcode,
    srggb12_1x12 = cv4l2.v4l2_mbus_pixelcode,
    jpeg_1x8 = cv4l2.v4l2_mbus_pixelcode,
    s5c_uyvy_jpeg_1x8 = cv4l2.v4l2_mbus_pixelcode,
    ahsv8888_1x32 = cv4l2.v4l2_mbus_pixelcode,
};

pub const SubdevFormatWhence = enum(u32) {
    try_ = cv4l2.v4l2_subdev_format_whence,
    active = cv4l2.v4l2_subdev_format_whence,
};

fn format_bits(value: anytype, writer: anytype) !void {
    inline for (std.meta.fields(@TypeOf(value))) |field| {
        if (@field(value, field.name)) {
            try writer.print("{s}, ", .{field.name});
        }
    }
}

pub const Capabilities = packed struct(u32) {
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

    pub fn format(self: Capabilities, writer: anytype) !void {
        try format_bits(self, writer);
    }
};

pub const PixelFormatFlags = packed struct(u32) {
    PREMUL_ALPHA: bool,
    SET_CSC: bool,
};

pub const Edid = extern struct {
    pad: u32,
    start_block: u32,
    blocks: u32,
    reserved: [5]u32,
    edid: *u8,
};

pub const CtrlH264Sps = extern struct {
    profile_idc: u8,
    constraint_set_flags: u8,
    level_idc: u8,
    seq_parameter_set_id: u8,
    chroma_format_idc: u8,
    bit_depth_luma_minus8: u8,
    bit_depth_chroma_minus8: u8,
    log2_max_frame_num_minus4: u8,
    pic_order_cnt_type: u8,
    log2_max_pic_order_cnt_lsb_minus4: u8,
    max_num_ref_frames: u8,
    num_ref_frames_in_pic_order_cnt_cycle: u8,
    offset_for_ref_frame: [255]i32,
    offset_for_non_ref_pic: i32,
    offset_for_top_to_bottom_field: i32,
    pic_width_in_mbs_minus1: u16,
    pic_height_in_map_units_minus1: u16,
    flags: u32,
};

pub const CtrlH264Pps = extern struct {
    pic_parameter_set_id: u8,
    seq_parameter_set_id: u8,
    num_slice_groups_minus1: u8,
    num_ref_idx_l0_default_active_minus1: u8,
    num_ref_idx_l1_default_active_minus1: u8,
    weighted_bipred_idc: u8,
    pic_init_qp_minus26: i8,
    pic_init_qs_minus26: i8,
    chroma_qp_index_offset: i8,
    second_chroma_qp_index_offset: i8,
    flags: u16,
};

pub const CtrlH264ScalingMatrix = extern struct {
    scaling_list_4x4: [6][15:0]u8,
    scaling_list_8x8: [6][63:0]u8,
};

pub const H264WeightFactors = extern struct {
    luma_weight: [32]i16,
    luma_offset: [32]i16,
    chroma_weight: [32][2]i16,
    chroma_offset: [32][2]i16,
};

pub const CtrlH264PredWeights = extern struct {
    luma_log2_weight_denom: u16,
    chroma_log2_weight_denom: u16,
    weight_factors: [2]H264WeightFactors,
};

pub const H264Reference = extern struct {
    fields: u8,
    index: u8,
};

pub const CtrlH264SliceParams = extern struct {
    header_bit_size: u32,
    first_mb_in_slice: u32,
    slice_type: u8,
    colour_plane_id: u8,
    redundant_pic_cnt: u8,
    cabac_init_idc: u8,
    slice_qp_delta: i8,
    slice_qs_delta: i8,
    disable_deblocking_filter_idc: u8,
    slice_alpha_c0_offset_div2: i8,
    slice_beta_offset_div2: i8,
    num_ref_idx_l0_active_minus1: u8,
    num_ref_idx_l1_active_minus1: u8,
    reserved: u8,
    ref_pic_list0: [32]H264Reference,
    ref_pic_list1: [32]H264Reference,
    flags: u32,
};

pub const H264DpbEntry = extern struct {
    reference_ts: u64,
    pic_num: u32,
    frame_num: u16,
    fields: u8,
    reserved: [4:0]u8,
    top_field_order_cnt: i32,
    bottom_field_order_cnt: i32,
    flags: u32,
};

pub const CtrlH264DecodeParams = extern struct {
    dpb: [16]H264DpbEntry,
    nal_ref_idc: u16,
    frame_num: u16,
    top_field_order_cnt: i32,
    bottom_field_order_cnt: i32,
    idr_pic_id: u16,
    pic_order_cnt_lsb: u16,
    delta_pic_order_cnt_bottom: i32,
    delta_pic_order_cnt0: i32,
    delta_pic_order_cnt1: i32,
    dec_ref_pic_marking_bit_size: u32,
    pic_order_cnt_bit_size: u32,
    slice_group_change_cycle: u32,
    reserved: u32,
    flags: u32,
};

pub const CtrlFwhtParams = extern struct {
    backward_ref_ts: u64,
    version: u32,
    width: u32,
    height: u32,
    flags: u32,
    colorspace: u32,
    xfer_func: u32,
    ycbcr_enc: u32,
    quantization: u32,
};

pub const Vp8Segment = extern struct {
    quant_update: [4]i8,
    lf_update: [4]i8,
    segment_probs: [2:0]u8,
    padding: u8,
    flags: u32,
};

pub const Vp8LoopFilter = extern struct {
    ref_frm_delta: [4]i8,
    mb_mode_delta: [4]i8,
    sharpness_level: u8,
    level: u8,
    padding: u16,
    flags: u32,
};

pub const Vp8Quantization = extern struct {
    y_ac_qi: u8,
    y_dc_delta: i8,
    y2_dc_delta: i8,
    y2_ac_delta: i8,
    uv_dc_delta: i8,
    uv_ac_delta: i8,
    padding: u16,
};

pub const Vp8Entropy = extern struct {
    coeff_probs: [4][8][3][10:0]u8,
    y_mode_probs: [3:0]u8,
    uv_mode_probs: [2:0]u8,
    mv_probs: [2][18:0]u8,
    padding: [2:0]u8,
};

pub const Vp8EntropyCoderState = extern struct {
    range: u8,
    value: u8,
    bit_count: u8,
    padding: u8,
};

pub const CtrlVp8Frame = extern struct {
    segment: Vp8Segment,
    lf: Vp8LoopFilter,
    quant: Vp8Quantization,
    entropy: Vp8Entropy,
    coder_state: Vp8EntropyCoderState,
    width: u16,
    height: u16,
    horizontal_scale: u8,
    vertical_scale: u8,
    version: u8,
    prob_skip_false: u8,
    prob_intra: u8,
    prob_last: u8,
    prob_gf: u8,
    num_dct_parts: u8,
    first_part_size: u32,
    first_part_header_bits: u32,
    dct_part_sizes: [8]u32,
    last_frame_ts: u64,
    golden_frame_ts: u64,
    alt_frame_ts: u64,
    flags: u64,
};

pub const CtrlMpeg2Sequence = extern struct {
    horizontal_size: u16,
    vertical_size: u16,
    vbv_buffer_size: u32,
    profile_and_level_indication: u16,
    chroma_format: u8,
    flags: u8,
};

pub const CtrlMpeg2Picture = extern struct {
    backward_ref_ts: u64,
    forward_ref_ts: u64,
    flags: u32,
    f_code: [2][1:0]u8,
    picture_coding_type: u8,
    picture_structure: u8,
    intra_dc_precision: u8,
    reserved: [4:0]u8,
};

pub const CtrlMpeg2Quantisation = extern struct {
    intra_quantiser_matrix: [63:0]u8,
    non_intra_quantiser_matrix: [63:0]u8,
    chroma_intra_quantiser_matrix: [63:0]u8,
    chroma_non_intra_quantiser_matrix: [63:0]u8,
};

pub const CtrlHevcSps = extern struct {
    video_parameter_set_id: u8,
    seq_parameter_set_id: u8,
    pic_width_in_luma_samples: u16,
    pic_height_in_luma_samples: u16,
    bit_depth_luma_minus8: u8,
    bit_depth_chroma_minus8: u8,
    log2_max_pic_order_cnt_lsb_minus4: u8,
    sps_max_dec_pic_buffering_minus1: u8,
    sps_max_num_reorder_pics: u8,
    sps_max_latency_increase_plus1: u8,
    log2_min_luma_coding_block_size_minus3: u8,
    log2_diff_max_min_luma_coding_block_size: u8,
    log2_min_luma_transform_block_size_minus2: u8,
    log2_diff_max_min_luma_transform_block_size: u8,
    max_transform_hierarchy_depth_inter: u8,
    max_transform_hierarchy_depth_intra: u8,
    pcm_sample_bit_depth_luma_minus1: u8,
    pcm_sample_bit_depth_chroma_minus1: u8,
    log2_min_pcm_luma_coding_block_size_minus3: u8,
    log2_diff_max_min_pcm_luma_coding_block_size: u8,
    num_short_term_ref_pic_sets: u8,
    num_long_term_ref_pics_sps: u8,
    chroma_format_idc: u8,
    sps_max_sub_layers_minus1: u8,
    reserved: [5:0]u8,
    flags: u64,
};

pub const CtrlHevcPps = extern struct {
    pic_parameter_set_id: u8,
    num_extra_slice_header_bits: u8,
    num_ref_idx_l0_default_active_minus1: u8,
    num_ref_idx_l1_default_active_minus1: u8,
    init_qp_minus26: i8,
    diff_cu_qp_delta_depth: u8,
    pps_cb_qp_offset: i8,
    pps_cr_qp_offset: i8,
    num_tile_columns_minus1: u8,
    num_tile_rows_minus1: u8,
    column_width_minus1: [19:0]u8,
    row_height_minus1: [21:0]u8,
    pps_beta_offset_div2: i8,
    pps_tc_offset_div2: i8,
    log2_parallel_merge_level_minus2: u8,
    reserved: u8,
    flags: u64,
};

pub const HevcDpbEntry = extern struct {
    timestamp: u64,
    flags: u8,
    field_pic: u8,
    reserved: u16,
    pic_order_cnt_val: i32,
};

pub const HevcPredWeightTable = extern struct {
    delta_luma_weight_l0: [16]i8,
    luma_offset_l0: [16]i8,
    delta_chroma_weight_l0: [16][2]i8,
    chroma_offset_l0: [16][2]i8,
    delta_luma_weight_l1: [16]i8,
    luma_offset_l1: [16]i8,
    delta_chroma_weight_l1: [16][2]i8,
    chroma_offset_l1: [16][2]i8,
    luma_log2_weight_denom: u8,
    delta_chroma_log2_weight_denom: i8,
};

pub const CtrlHevcSliceParams = extern struct {
    bit_size: u32,
    data_byte_offset: u32,
    num_entry_point_offsets: u32,
    nal_unit_type: u8,
    nuh_temporal_id_plus1: u8,
    slice_type: u8,
    colour_plane_id: u8,
    slice_pic_order_cnt: i32,
    num_ref_idx_l0_active_minus1: u8,
    num_ref_idx_l1_active_minus1: u8,
    collocated_ref_idx: u8,
    five_minus_max_num_merge_cand: u8,
    slice_qp_delta: i8,
    slice_cb_qp_offset: i8,
    slice_cr_qp_offset: i8,
    slice_act_y_qp_offset: i8,
    slice_act_cb_qp_offset: i8,
    slice_act_cr_qp_offset: i8,
    slice_beta_offset_div2: i8,
    slice_tc_offset_div2: i8,
    pic_struct: u8,
    reserved0: [2:0]u8,
    slice_segment_addr: u32,
    ref_idx_l0: [15:0]u8,
    ref_idx_l1: [15:0]u8,
    short_term_ref_pic_set_size: u16,
    long_term_ref_pic_set_size: u16,
    pred_weight_table: HevcPredWeightTable,
    reserved1: [1:0]u8,
    flags: u64,
};

pub const CtrlHevcDecodeParams = extern struct {
    pic_order_cnt_val: i32,
    short_term_ref_pic_set_size: u16,
    long_term_ref_pic_set_size: u16,
    num_active_dpb_entries: u8,
    num_poc_st_curr_before: u8,
    num_poc_st_curr_after: u8,
    num_poc_lt_curr: u8,
    poc_st_curr_before: [15:0]u8,
    poc_st_curr_after: [15:0]u8,
    poc_lt_curr: [15:0]u8,
    num_delta_pocs_of_ref_rps_idx: u8,
    reserved: [2:0]u8,
    dpb: [16]HevcDpbEntry,
    flags: u64,
};

pub const CtrlHevcScalingMatrix = extern struct {
    scaling_list_4x4: [6][15:0]u8,
    scaling_list_8x8: [6][63:0]u8,
    scaling_list_16x16: [6][63:0]u8,
    scaling_list_32x32: [2][63:0]u8,
    scaling_list_dc_coef_16x16: [5:0]u8,
    scaling_list_dc_coef_32x32: [1:0]u8,
};

pub const CtrlHdr10CllInfo = extern struct {
    max_content_light_level: u16,
    max_pic_average_light_level: u16,
};

pub const CtrlHdr10MasteringDisplay = extern struct {
    display_primaries_x: [3]u16,
    display_primaries_y: [3]u16,
    white_point_x: u16,
    white_point_y: u16,
    max_display_mastering_luminance: u32,
    min_display_mastering_luminance: u32,
};

pub const Vp9LoopFilter = extern struct {
    ref_deltas: [4]i8,
    mode_deltas: [2]i8,
    level: u8,
    sharpness: u8,
    flags: u8,
    reserved: [6:0]u8,
};

pub const Vp9Quantization = extern struct {
    base_q_idx: u8,
    delta_q_y_dc: i8,
    delta_q_uv_dc: i8,
    delta_q_uv_ac: i8,
    reserved: [3:0]u8,
};

pub const Vp9Segmentation = extern struct {
    feature_data: [8][4]i16,
    feature_enabled: [7:0]u8,
    tree_probs: [6:0]u8,
    pred_probs: [2:0]u8,
    flags: u8,
    reserved: [4:0]u8,
};

pub const CtrlVp9Frame = extern struct {
    lf: Vp9LoopFilter,
    quant: Vp9Quantization,
    seg: Vp9Segmentation,
    flags: u32,
    compressed_header_size: u16,
    uncompressed_header_size: u16,
    frame_width_minus_1: u16,
    frame_height_minus_1: u16,
    render_width_minus_1: u16,
    render_height_minus_1: u16,
    last_frame_ts: u64,
    golden_frame_ts: u64,
    alt_frame_ts: u64,
    ref_frame_sign_bias: u8,
    reset_frame_context: u8,
    frame_context_idx: u8,
    profile: u8,
    bit_depth: u8,
    interpolation_filter: u8,
    tile_cols_log2: u8,
    tile_rows_log2: u8,
    reference_mode: u8,
    reserved: [6:0]u8,
};

pub const Vp9MvProbs = extern struct {
    joint: [2:0]u8,
    sign: [1:0]u8,
    classes: [2][9:0]u8,
    class0_bit: [1:0]u8,
    bits: [2][9:0]u8,
    class0_fr: [2][2][2:0]u8,
    fr: [2][2:0]u8,
    class0_hp: [1:0]u8,
    hp: [1:0]u8,
};

pub const CtrlVp9CompressedHdr = extern struct {
    tx_mode: u8,
    tx8: [2][0:0]u8,
    tx16: [2][1:0]u8,
    tx32: [2][2:0]u8,
    coef: [4][2][2][6][6][2:0]u8,
    skip: [2:0]u8,
    inter_mode: [7][2:0]u8,
    interp_filter: [4][1:0]u8,
    is_inter: [3:0]u8,
    comp_mode: [4:0]u8,
    single_ref: [5][1:0]u8,
    comp_ref: [4:0]u8,
    y_mode: [4][8:0]u8,
    uv_mode: [10][8:0]u8,
    partition: [16][2:0]u8,
    mv: Vp9MvProbs,
};

pub const CtrlAv1Sequence = extern struct {
    flags: u32,
    seq_profile: u8,
    order_hint_bits: u8,
    bit_depth: u8,
    reserved: u8,
    max_frame_width_minus_1: u16,
    max_frame_height_minus_1: u16,
};

pub const CtrlAv1TileGroupEntry = extern struct {
    tile_offset: u32,
    tile_size: u32,
    tile_row: u32,
    tile_col: u32,
};

pub const Av1GlobalMotion = extern struct {
    flags: [7:0]u8,
    type: [8]u32,
    params: [8][6]i32,
    invalid: u8,
    reserved: [2:0]u8,
};

pub const Av1LoopRestoration = extern struct {
    flags: u8,
    lr_unit_shift: u8,
    lr_uv_shift: u8,
    reserved: u8,
    frame_restoration_type: [3]u32,
    loop_restoration_size: [3]u32,
};

pub const Av1Cdef = extern struct {
    damping_minus_3: u8,
    bits: u8,
    y_pri_strength: [7:0]u8,
    y_sec_strength: [7:0]u8,
    uv_pri_strength: [7:0]u8,
    uv_sec_strength: [7:0]u8,
};

pub const Av1Segmentation = extern struct {
    flags: u8,
    last_active_seg_id: u8,
    feature_enabled: [7:0]u8,
    feature_data: [8][8]i16,
};

pub const Av1LoopFilter = extern struct {
    flags: u8,
    level: [3:0]u8,
    sharpness: u8,
    ref_deltas: [8]i8,
    mode_deltas: [2]i8,
    delta_lf_res: u8,
};

pub const Av1Quantization = extern struct {
    flags: u8,
    base_q_idx: u8,
    delta_q_y_dc: i8,
    delta_q_u_dc: i8,
    delta_q_u_ac: i8,
    delta_q_v_dc: i8,
    delta_q_v_ac: i8,
    qm_y: u8,
    qm_u: u8,
    qm_v: u8,
    delta_q_res: u8,
};

pub const Av1TileInfo = extern struct {
    flags: u8,
    context_update_tile_id: u8,
    tile_cols: u8,
    tile_rows: u8,
    mi_col_starts: [65]u32,
    mi_row_starts: [65]u32,
    width_in_sbs_minus_1: [64]u32,
    height_in_sbs_minus_1: [64]u32,
    tile_size_bytes: u8,
    reserved: [2:0]u8,
};

pub const CtrlAv1Frame = extern struct {
    tile_info: Av1TileInfo,
    quantization: Av1Quantization,
    superres_denom: u8,
    segmentation: Av1Segmentation,
    loop_filter: Av1LoopFilter,
    cdef: Av1Cdef,
    skip_mode_frame: [1:0]u8,
    primary_ref_frame: u8,
    loop_restoration: Av1LoopRestoration,
    global_motion: Av1GlobalMotion,
    flags: u32,
    frame_type: u32,
    order_hint: u32,
    upscaled_width: u32,
    interpolation_filter: u32,
    tx_mode: u32,
    frame_width_minus_1: u32,
    frame_height_minus_1: u32,
    render_width_minus_1: u16,
    render_height_minus_1: u16,
    current_frame_id: u32,
    buffer_removal_time: [32]u32,
    reserved: [3:0]u8,
    order_hints: [8]u32,
    reference_frame_ts: [8]u64,
    ref_frame_idx: [7]i8,
    refresh_frame_flags: u8,
};

pub const CtrlAv1FilmGrain = extern struct {
    flags: u8,
    cr_mult: u8,
    grain_seed: u16,
    film_grain_params_ref_idx: u8,
    num_y_points: u8,
    point_y_value: [15:0]u8,
    point_y_scaling: [15:0]u8,
    num_cb_points: u8,
    point_cb_value: [15:0]u8,
    point_cb_scaling: [15:0]u8,
    num_cr_points: u8,
    point_cr_value: [15:0]u8,
    point_cr_scaling: [15:0]u8,
    grain_scaling_minus_8: u8,
    ar_coeff_lag: u8,
    ar_coeffs_y_plus_128: [24:0]u8,
    ar_coeffs_cb_plus_128: [24:0]u8,
    ar_coeffs_cr_plus_128: [24:0]u8,
    ar_coeff_shift_minus_6: u8,
    grain_scale_shift: u8,
    cb_mult: u8,
    cb_luma_mult: u8,
    cr_luma_mult: u8,
    cb_offset: u16,
    cr_offset: u16,
    reserved: [3:0]u8,
};

pub const Rect = extern struct {
    left: i32,
    top: i32,
    width: u32,
    height: u32,
};

pub const Fract = extern struct {
    numerator: u32,
    denominator: u32,
};

pub const Area = extern struct {
    width: u32,
    height: u32,
};

pub const Capability = extern struct {
    driver: [15:0]u8,
    card: [31:0]u8,
    bus_info: [31:0]u8,
    version: u32,
    capabilities: Capabilities,
    device_caps: Capabilities,
    reserved: [3]u32,
};

pub const PixFormat = extern struct {
    pub const M0 = extern struct {
        ycbcr_enc: YcbcrEncoding,
        hsv_enc: HsvEncoding,
    };
    width: u32,
    height: u32,
    pixelformat: PixelFormat,
    field: Field,
    bytesperline: u32,
    sizeimage: u32,
    colorspace: Colorspace,
    priv: u32,
    flags: PixelFormatFlags,
    m0: PixFormat.M0,
    quantization: Quantization,
    xfer_func: XferFunc,
};

pub const Fmtdesc = extern struct {
    index: u32,
    type: BufType,
    flags: u32,
    description: [31:0]u8,
    pixelformat: PixelFormat,
    mbus_code: u32,
    reserved: [3]u32,
};

pub const FrmsizeDiscrete = extern struct {
    width: u32,
    height: u32,
};

pub const FrmsizeStepwise = extern struct {
    min_width: u32,
    max_width: u32,
    step_width: u32,
    min_height: u32,
    max_height: u32,
    step_height: u32,
};

pub const Frmsizeenum = extern struct {
    pub const M1 = extern struct {
        discrete: FrmsizeDiscrete,
        stepwise: FrmsizeStepwise,
    };
    index: u32,
    pixel_format: u32,
    type: Frmsizetypes,
    m1: Frmsizeenum.M1,
    reserved: [2]u32,
};

pub const FrmivalStepwise = extern struct {
    min: Fract,
    max: Fract,
    step: Fract,
};

pub const Frmivalenum = extern struct {
    pub const M2 = extern struct {
        discrete: Fract,
        stepwise: FrmivalStepwise,
    };
    index: u32,
    pixel_format: u32,
    width: u32,
    height: u32,
    type: Frmivaltypes,
    m2: Frmivalenum.M2,
    reserved: [2]u32,
};

pub const Timecode = extern struct {
    type: u32,
    flags: u32,
    frames: u8,
    seconds: u8,
    minutes: u8,
    hours: u8,
    userbits: [4]u8,
};

pub const Jpegcompression = extern struct {
    quality: i32,
    APPn: i32,
    APP_len: i32,
    APP_data: [60]i8,
    COM_len: i32,
    COM_data: [60]i8,
    jpeg_markers: u32,
};

pub const Requestbuffers = extern struct {
    count: u32,
    type: u32,
    memory: u32,
    capabilities: u32,
    flags: u8,
    reserved: [3]u8,
};

pub const Plane = extern struct {
    pub const M3 = extern struct {
        mem_offset: u32,
        userptr: u64,
        fd: i32,
    };
    bytesused: u32,
    length: u32,
    m: Plane.M3,
    data_offset: u32,
    reserved: [11]u32,
};

pub const Buffer = extern struct {
    pub const M4 = extern struct {
        offset: u32,
        userptr: u64,
        planes: *Plane,
        fd: i32,
    };
    pub const M5 = extern struct {
        request_fd: i32,
        reserved: u32,
    };
    index: u32,
    type: u32,
    bytesused: u32,
    flags: u32,
    field: u32,
    timestamp: timeval,
    timecode: Timecode,
    sequence: u32,
    memory: u32,
    m: Buffer.M4,
    length: u32,
    reserved2: u32,
    m5: Buffer.M5,
};

pub const Exportbuffer = extern struct {
    type: u32,
    index: u32,
    plane: u32,
    flags: u32,
    fd: i32,
    reserved: [11]u32,
};

pub const Framebuffer = extern struct {
    pub const M6 = extern struct {
        width: u32,
        height: u32,
        pixelformat: PixelFormat,
        field: u32,
        bytesperline: u32,
        sizeimage: u32,
        colorspace: u32,
        priv: u32,
    };
    capability: u32,
    flags: u32,
    base: *null,
    fmt: M6,
};

pub const Clip = extern struct {
    c: Rect,
    next: *Clip,
};

pub const Window = extern struct {
    w: Rect,
    field: u32,
    chromakey: u32,
    clips: *Clip,
    clipcount: u32,
    bitmap: *null,
    global_alpha: u8,
};

pub const Captureparm = extern struct {
    capability: u32,
    capturemode: u32,
    timeperframe: Fract,
    extendedmode: u32,
    readbuffers: u32,
    reserved: [4]u32,
};

pub const Outputparm = extern struct {
    capability: u32,
    outputmode: u32,
    timeperframe: Fract,
    extendedmode: u32,
    writebuffers: u32,
    reserved: [4]u32,
};

pub const Cropcap = extern struct {
    type: u32,
    bounds: Rect,
    defrect: Rect,
    pixelaspect: Fract,
};

pub const Crop = extern struct {
    type: u32,
    c: Rect,
};

pub const Selection = extern struct {
    type: u32,
    target: u32,
    flags: u32,
    r: Rect,
    reserved: [9]u32,
};

pub const Standard = extern struct {
    index: u32,
    id: u64,
    name: [23:0]u8,
    frameperiod: Fract,
    framelines: u32,
    reserved: [4]u32,
};

pub const BtTimings = extern struct {
    width: u32,
    height: u32,
    interlaced: u32,
    polarities: u32,
    pixelclock: u64,
    hfrontporch: u32,
    hsync: u32,
    hbackporch: u32,
    vfrontporch: u32,
    vsync: u32,
    vbackporch: u32,
    il_vfrontporch: u32,
    il_vsync: u32,
    il_vbackporch: u32,
    standards: u32,
    flags: u32,
    picture_aspect: Fract,
    cea861_vic: u8,
    hdmi_vic: u8,
    reserved: [46]u8,
};

pub const DvTimings = extern struct {
    pub const M7 = extern struct {
        bt: BtTimings,
        reserved: [32]u32,
    };
    type: u32,
    m7: DvTimings.M7,
};

pub const EnumDvTimings = extern struct {
    index: u32,
    pad: u32,
    reserved: [2]u32,
    timings: DvTimings,
};

pub const BtTimingsCap = extern struct {
    min_width: u32,
    max_width: u32,
    min_height: u32,
    max_height: u32,
    min_pixelclock: u64,
    max_pixelclock: u64,
    standards: u32,
    capabilities: u32,
    reserved: [16]u32,
};

pub const DvTimingsCap = extern struct {
    pub const M8 = extern struct {
        bt: BtTimingsCap,
        raw_data: [32]u32,
    };
    type: u32,
    pad: u32,
    reserved: [2]u32,
    m8: DvTimingsCap.M8,
};

pub const Input = extern struct {
    index: u32,
    name: [31:0]u8,
    type: u32,
    audioset: u32,
    tuner: u32,
    std: u64,
    status: u32,
    capabilities: u32,
    reserved: [3]u32,
};

pub const Output = extern struct {
    index: u32,
    name: [31:0]u8,
    type: u32,
    audioset: u32,
    modulator: u32,
    std: u64,
    capabilities: u32,
    reserved: [3]u32,
};

pub const Control = extern struct {
    id: u32,
    value: i32,
};

pub const ExtControl = extern struct {
    pub const M9 = extern struct {
        value: i32,
        value64: i64,
        string: *i8,
        p_u8: *u8,
        p_u16: *u16,
        p_u32: *u32,
        p_s32: *i32,
        p_s64: *i64,
        p_area: *Area,
        p_h264_sps: *CtrlH264Sps,
        p_h264_pps: *CtrlH264Pps,
        p_h264_scaling_matrix: *CtrlH264ScalingMatrix,
        p_h264_pred_weights: *CtrlH264PredWeights,
        p_h264_slice_params: *CtrlH264SliceParams,
        p_h264_decode_params: *CtrlH264DecodeParams,
        p_fwht_params: *CtrlFwhtParams,
        p_vp8_frame: *CtrlVp8Frame,
        p_mpeg2_sequence: *CtrlMpeg2Sequence,
        p_mpeg2_picture: *CtrlMpeg2Picture,
        p_mpeg2_quantisation: *CtrlMpeg2Quantisation,
        p_vp9_compressed_hdr_probs: *CtrlVp9CompressedHdr,
        p_vp9_frame: *CtrlVp9Frame,
        p_hevc_sps: *CtrlHevcSps,
        p_hevc_pps: *CtrlHevcPps,
        p_hevc_slice_params: *CtrlHevcSliceParams,
        p_hevc_scaling_matrix: *CtrlHevcScalingMatrix,
        p_hevc_decode_params: *CtrlHevcDecodeParams,
        p_av1_sequence: *CtrlAv1Sequence,
        p_av1_tile_group_entry: *CtrlAv1TileGroupEntry,
        p_av1_frame: *CtrlAv1Frame,
        p_av1_film_grain: *CtrlAv1FilmGrain,
        p_hdr10_cll_info: *CtrlHdr10CllInfo,
        p_hdr10_mastering_display: *CtrlHdr10MasteringDisplay,
        ptr: *null,
    };
    id: u32,
    size: u32,
    reserved2: [1]u32,
    m9: ExtControl.M9,
};

pub const ExtControls = extern struct {
    pub const M10 = extern struct {
        ctrl_class: u32,
        which: u32,
    };
    m10: ExtControls.M10,
    count: u32,
    error_idx: u32,
    request_fd: i32,
    reserved: [1]u32,
    controls: *ExtControl,
};

pub const Queryctrl = extern struct {
    id: u32,
    type: u32,
    name: [31:0]u8,
    minimum: i32,
    maximum: i32,
    step: i32,
    default_value: i32,
    flags: u32,
    reserved: [2]u32,
};

pub const QueryExtCtrl = extern struct {
    id: u32,
    type: u32,
    name: [32]i8,
    minimum: i64,
    maximum: i64,
    step: u64,
    default_value: i64,
    flags: u32,
    elem_size: u32,
    elems: u32,
    nr_of_dims: u32,
    dims: [4]u32,
    reserved: [32]u32,
};

pub const Querymenu = extern struct {
    pub const M11 = extern struct {
        name: [31:0]u8,
        value: i64,
    };
    id: u32,
    index: u32,
    m11: Querymenu.M11,
    reserved: u32,
};

pub const Tuner = extern struct {
    index: u32,
    name: [31:0]u8,
    type: u32,
    capability: u32,
    rangelow: u32,
    rangehigh: u32,
    rxsubchans: u32,
    audmode: u32,
    signal: i32,
    afc: i32,
    reserved: [4]u32,
};

pub const Modulator = extern struct {
    index: u32,
    name: [31:0]u8,
    capability: u32,
    rangelow: u32,
    rangehigh: u32,
    txsubchans: u32,
    type: u32,
    reserved: [3]u32,
};

pub const Frequency = extern struct {
    tuner: u32,
    type: u32,
    frequency: u32,
    reserved: [8]u32,
};

pub const FrequencyBand = extern struct {
    tuner: u32,
    type: u32,
    index: u32,
    capability: u32,
    rangelow: u32,
    rangehigh: u32,
    modulation: u32,
    reserved: [9]u32,
};

pub const HwFreqSeek = extern struct {
    tuner: u32,
    type: u32,
    seek_upward: u32,
    wrap_around: u32,
    spacing: u32,
    rangelow: u32,
    rangehigh: u32,
    reserved: [5]u32,
};

pub const RdsData = extern struct {
    lsb: u8,
    msb: u8,
    block: u8,
};

pub const Audio = extern struct {
    index: u32,
    name: [31:0]u8,
    capability: u32,
    mode: u32,
    reserved: [2]u32,
};

pub const Audioout = extern struct {
    index: u32,
    name: [31:0]u8,
    capability: u32,
    mode: u32,
    reserved: [2]u32,
};

pub const EncIdxEntry = extern struct {
    offset: u64,
    pts: u64,
    length: u32,
    flags: u32,
    reserved: [2]u32,
};

pub const EncIdx = extern struct {
    entries: u32,
    entries_cap: u32,
    reserved: [4]u32,
    entry: [64]EncIdxEntry,
};

pub const EncoderCmd = extern struct {
    pub const M12 = extern struct {
        pub const M21 = extern struct {
            data: [8]u32,
        };
        raw: M21,
    };
    cmd: u32,
    flags: u32,
    m12: EncoderCmd.M12,
};

pub const DecoderCmd = extern struct {
    pub const M13 = extern struct {
        pub const M22 = extern struct {
            pts: u64,
        };
        pub const M23 = extern struct {
            speed: i32,
            format: u32,
        };
        pub const M24 = extern struct {
            data: [16]u32,
        };
        stop: M22,
        start: M23,
        raw: M24,
    };
    cmd: u32,
    flags: u32,
    m13: DecoderCmd.M13,
};

pub const VbiFormat = extern struct {
    sampling_rate: u32,
    offset: u32,
    samples_per_line: u32,
    sample_format: u32,
    start: [2]i32,
    count: [2]u32,
    flags: u32,
    reserved: [2]u32,
};

pub const SlicedVbiFormat = extern struct {
    service_set: u16,
    service_lines: [2][24]u16,
    io_size: u32,
    reserved: [2]u32,
};

pub const SlicedVbiCap = extern struct {
    service_set: u16,
    service_lines: [2][24]u16,
    type: u32,
    reserved: [3]u32,
};

pub const SlicedVbiData = extern struct {
    id: u32,
    field: u32,
    line: u32,
    reserved: u32,
    data: [47:0]u8,
};

pub const MpegVbiItv0Line = extern struct {
    id: u8,
    data: [41:0]u8,
};

pub const MpegVbiItv0 = extern struct {
    linemask: [2]u32,
    line: [35]MpegVbiItv0Line,
};

pub const Mpegvbiitv0 = extern struct {
    line: [36]MpegVbiItv0Line,
};

pub const MpegVbiFmtIvtv = extern struct {
    pub const M14 = extern struct {
        itv0: MpegVbiItv0,
        ITV0: Mpegvbiitv0,
    };
    magic: [3:0]u8,
    m14: MpegVbiFmtIvtv.M14,
};

pub const PlanePixFormat = extern struct {
    sizeimage: u32,
    bytesperline: u32,
    reserved: [6]u16,
};

pub const PixFormatMplane = extern struct {
    pub const M15 = extern struct {
        ycbcr_enc: u8,
        hsv_enc: u8,
    };
    width: u32,
    height: u32,
    pixelformat: PixelFormat,
    field: u32,
    colorspace: u32,
    plane_fmt: [8]PlanePixFormat,
    num_planes: u8,
    flags: u8,
    m15: PixFormatMplane.M15,
    quantization: u8,
    xfer_func: u8,
    reserved: [7]u8,
};

pub const SdrFormat = extern struct {
    pixelformat: PixelFormat,
    buffersize: u32,
    reserved: [24]u8,
};

pub const MetaFormat = extern struct {
    dataformat: u32,
    buffersize: u32,
};

pub const Format = extern struct {
    pub const M16 = extern struct {
        pix: PixFormat,
        pix_mp: PixFormatMplane,
        win: Window,
        vbi: VbiFormat,
        sliced: SlicedVbiFormat,
        sdr: SdrFormat,
        meta: MetaFormat,
        raw_data: [199:0]u8,
    };
    type: u32,
    fmt: Format.M16,
};

pub const Streamparm = extern struct {
    pub const M17 = extern struct {
        capture: Captureparm,
        output: Outputparm,
        raw_data: [199:0]u8,
    };
    type: u32,
    parm: Streamparm.M17,
};

pub const EventVsync = extern struct {
    field: u8,
};

pub const EventCtrl = extern struct {
    pub const M18 = extern struct {
        value: i32,
        value64: i64,
    };
    changes: u32,
    type: u32,
    m18: EventCtrl.M18,
    flags: u32,
    minimum: i32,
    maximum: i32,
    step: i32,
    default_value: i32,
};

pub const EventFrameSync = extern struct {
    frame_sequence: u32,
};

pub const EventSrcChange = extern struct {
    changes: u32,
};

pub const EventMotionDet = extern struct {
    flags: u32,
    frame_sequence: u32,
    region_mask: u32,
};

pub const Event = extern struct {
    pub const M19 = extern struct {
        vsync: EventVsync,
        ctrl: EventCtrl,
        frame_sync: EventFrameSync,
        src_change: EventSrcChange,
        motion_det: EventMotionDet,
        data: [63:0]u8,
    };
    type: u32,
    u: Event.M19,
    pending: u32,
    sequence: u32,
    timestamp: timespec,
    id: u32,
    reserved: [8]u32,
};

pub const EventSubscription = extern struct {
    type: u32,
    id: u32,
    flags: u32,
    reserved: [5]u32,
};

pub const DbgMatch = extern struct {
    pub const M20 = extern struct {
        addr: u32,
        name: [32]i8,
    };
    type: u32,
    m20: DbgMatch.M20,
};

pub const DbgRegister = extern struct {
    match: DbgMatch,
    size: u32,
    reg: u64,
    val: u64,
};

pub const DbgChipInfo = extern struct {
    match: DbgMatch,
    name: [32]i8,
    flags: u32,
    reserved: [32]u32,
};

pub const CreateBuffers = extern struct {
    index: u32,
    count: u32,
    memory: u32,
    format: Format,
    capabilities: u32,
    flags: u32,
    max_num_buffers: u32,
    reserved: [5]u32,
};

pub const MbusFramefmt = extern struct {
    pub const M25 = extern struct {
        ycbcr_enc: u16,
        hsv_enc: u16,
    };
    width: u32,
    height: u32,
    code: u32,
    field: u32,
    colorspace: u32,
    m25: MbusFramefmt.M25,
    quantization: u16,
    xfer_func: u16,
    flags: u16,
    reserved: [10]u16,
};

pub const SubdevFormat = extern struct {
    which: u32,
    pad: u32,
    format: MbusFramefmt,
    stream: u32,
    reserved: [7]u32,
};

pub const SubdevCrop = extern struct {
    which: u32,
    pad: u32,
    rect: Rect,
    stream: u32,
    reserved: [7]u32,
};

pub const SubdevMbusCodeEnum = extern struct {
    pad: u32,
    index: u32,
    code: u32,
    which: u32,
    flags: u32,
    stream: u32,
    reserved: [6]u32,
};

pub const SubdevFrameSizeEnum = extern struct {
    index: u32,
    pad: u32,
    code: u32,
    min_width: u32,
    max_width: u32,
    min_height: u32,
    max_height: u32,
    which: u32,
    stream: u32,
    reserved: [7]u32,
};

pub const SubdevFrameInterval = extern struct {
    pad: u32,
    interval: Fract,
    stream: u32,
    which: u32,
    reserved: [7]u32,
};

pub const SubdevFrameIntervalEnum = extern struct {
    index: u32,
    pad: u32,
    code: u32,
    width: u32,
    height: u32,
    interval: Fract,
    which: u32,
    stream: u32,
    reserved: [7]u32,
};

pub const SubdevSelection = extern struct {
    which: u32,
    pad: u32,
    target: u32,
    flags: u32,
    r: Rect,
    stream: u32,
    reserved: [7]u32,
};

pub const SubdevCapability = extern struct {
    version: u32,
    capabilities: u32,
    reserved: [14]u32,
};

pub const SubdevRoute = extern struct {
    sink_pad: u32,
    sink_stream: u32,
    source_pad: u32,
    source_stream: u32,
    flags: u32,
    reserved: [5]u32,
};

pub const SubdevRouting = extern struct {
    which: u32,
    num_routes: u32,
    routes: u64,
    reserved: [6]u32,
};

pub const SubdevClientCapability = extern struct {
    capabilities: u64,
};
