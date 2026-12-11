import 'craft_guides.dart';

/// 脸型轮廓类型，用于绘制示意图。
enum FaceSilhouette { round, square, long, oval, heart, diamond }

/// 头型侧面轮廓类型，用于绘制示意图。
enum HeadSilhouette { round, flat, pointed, wide, long, uneven }

class FaceShapeProfile {
  const FaceShapeProfile({
    required this.id,
    required this.name,
    required this.tagline,
    required this.traits,
    required this.goal,
    required this.works,
    required this.avoid,
    required this.keywords,
    required this.barberScript,
    required this.silhouette,
  });

  final String id;
  final String name;
  final String tagline;
  final List<String> traits;
  final String goal;
  final List<String> works;
  final List<String> avoid;
  final List<String> keywords;
  final String barberScript;
  final FaceSilhouette silhouette;
}

class HeadShapeProfile {
  const HeadShapeProfile({
    required this.id,
    required this.name,
    required this.tagline,
    required this.traits,
    required this.solutions,
    required this.avoid,
    required this.barberScript,
    required this.silhouette,
  });

  final String id;
  final String name;
  final String tagline;
  final List<String> traits;
  final List<String> solutions;
  final List<String> avoid;
  final String barberScript;
  final HeadSilhouette silhouette;
}

class TextureProfile {
  const TextureProfile({
    required this.id,
    required this.name,
    required this.tagline,
    required this.traits,
    required this.care,
    required this.avoid,
    required this.silhouette,
  });

  final String id;
  final String name;
  final String tagline;
  final List<String> traits;
  final List<String> care;
  final List<String> avoid;
  final String silhouette;
}

class DetailPoint {
  const DetailPoint({
    required this.title,
    required this.why,
    required this.check,
  });

  final String title;
  final String why;
  final String check;
}

class DetailStage {
  const DetailStage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.points,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<DetailPoint> points;
}

const List<FaceShapeProfile> faceShapeProfiles = <FaceShapeProfile>[
  FaceShapeProfile(
    id: 'round',
    name: '圆脸',
    tagline: '线条圆润，需要把纵向比例拉出来',
    traits: <String>[
      '脸长与脸宽接近，下颌线弧度明显',
      '面颊有肉感，笑起来更显圆',
      '额头与颧骨宽度差不多',
    ],
    goal: '在头顶增加高度、两侧保持收紧，让视觉从上往下走，而不是向两边散。',
    works: <String>[
      '顶部有高度、两侧短的纹理短发或前刺',
      '侧分、露额，把额头打开拉长脸型',
      '耳下或锁骨长度的中长发，用脸周纵向线条收窄',
    ],
    avoid: <String>[
      '齐刘海到眉毛且完全贴住额头，会压扁脸长',
      '两侧蓬开、太阳穴加宽的圆形轮廓',
      '下颌位置一刀切的厚重波波头',
    ],
    keywords: <String>['短发', '前刺', '侧分', '中长发', '露额'],
    barberScript: '我想拉长脸型：两侧收窄不蓬开，顶部保留高度，刘海不要压住额头。',
    silhouette: FaceSilhouette.round,
  ),
  FaceShapeProfile(
    id: 'square',
    name: '方脸',
    tagline: '轮廓硬朗，需要用弧度柔化转角',
    traits: <String>[
      '额头、颧骨、下颌宽度接近',
      '下颌角明显，正面轮廓偏方',
      '骨相立体，适合干净利落的线条',
    ],
    goal: '用顶部高度和柔和的侧向线条，削弱下颌的横向宽度。',
    works: <String>[
      '顶部蓬松、侧区渐变的短发或短寸',
      '带微卷的中长发，用卷度柔化下颌角',
      '侧分背头，把视觉引向头顶与侧后方',
    ],
    avoid: <String>[
      '与下颌齐平、厚且直的一刀切',
      '完全贴头皮的中分直发，会放大方形轮廓',
      '过宽的鬓角或两侧堆积的发量',
    ],
    keywords: <String>['纹理', '侧分', '微卷', '短发', '渐变'],
    barberScript: '下颌比较方，我想用顶部高度和两侧收窄来柔化轮廓，发尾不要太厚。',
    silhouette: FaceSilhouette.square,
  ),
  FaceShapeProfile(
    id: 'long',
    name: '长脸',
    tagline: '纵向偏长，需要在两侧补宽度',
    traits: <String>[
      '脸长明显大于脸宽',
      '额头或下巴偏长',
      '侧脸线条干净，容易显瘦',
    ],
    goal: '把视觉横向拉开：增加两侧发量、用刘海截断额头长度。',
    works: <String>[
      '带刘海的碎盖、法式刘海，缩短额头视觉长度',
      '两侧保留重量的中长发或卷发',
      '下巴以上长度的波波头，横向撑住脸型',
    ],
    avoid: <String>[
      '顶部过高、两侧剃到极短的组合',
      '完全露额的大背头，会继续拉长脸型',
      '过长的直发贴脸垂下',
    ],
    keywords: <String>['刘海', '碎盖', '中长发', '微卷', '波波头'],
    barberScript: '脸偏长，两侧要保留一些重量，刘海稍微盖一点额头，顶部不要太高。',
    silhouette: FaceSilhouette.long,
  ),
  FaceShapeProfile(
    id: 'oval',
    name: '椭圆脸',
    tagline: '比例均衡，可尝试空间最大',
    traits: <String>[
      '脸长约为脸宽的 1.5 倍',
      '额头略宽于下颌，线条流畅',
      '大多数发型都能成立',
    ],
    goal: '保持发根支撑，别让好比例被贴头皮的轮廓拖累。',
    works: <String>[
      '露额短发、侧分、背头都能成立',
      '中长发、卷发可自由尝试',
      '想突破时可以试不对称刘海或狼尾',
    ],
    avoid: <String>[
      '完全贴头皮且没有层次的轮廓',
      '产品过量导致发根塌陷',
      '过度打薄让发尾毛躁',
    ],
    keywords: <String>['短发', '纹理', '侧分', '中长发', '卷发'],
    barberScript: '脸型比较均衡，按这款发型原样剪就好，重点是发根要有支撑。',
    silhouette: FaceSilhouette.oval,
  ),
  FaceShapeProfile(
    id: 'heart',
    name: '心形脸',
    tagline: '额头偏宽，需要平衡下半张脸',
    traits: <String>[
      '额头或颧骨较宽，下颌偏窄',
      '下巴尖，脸型上宽下窄',
      '刘海容易抢走比例',
    ],
    goal: '弱化额头宽度、在下颌附近补一点体积，让上下比例更接近。',
    works: <String>[
      '八字刘海、侧分刘海，遮住额头两侧',
      '下巴附近有弧度或外翻的中短发',
      '头顶不过高的纹理短发',
    ],
    avoid: <String>[
      '厚重齐刘海加两侧全部露出',
      '头顶过高，会进一步放大上宽下窄',
      '发尾全部向内收，让下颌更尖',
    ],
    keywords: <String>['八字刘海', '侧分', '中短发', '外翻', '纹理'],
    barberScript: '额头略宽、下巴偏尖，刘海帮我在两侧遮一点，发尾保留下方重量。',
    silhouette: FaceSilhouette.heart,
  ),
  FaceShapeProfile(
    id: 'diamond',
    name: '菱形脸',
    tagline: '颧骨突出，需要弱化最宽点',
    traits: <String>[
      '颧骨是全脸最宽的位置',
      '额头与下颌相对窄',
      '太阳穴容易显凹',
    ],
    goal: '在太阳穴与下颌补体积，避免把最宽点继续放大。',
    works: <String>[
      '耳前保留碎发、太阳穴有覆盖的刘海',
      '中长微卷，用弧度填住太阳穴',
      '侧分并保留一点鬓角',
    ],
    avoid: <String>[
      '两侧剃到极短，直接露出颧骨宽度',
      '全部向后梳且没有脸周碎发',
      '头顶过窄、发尾过贴',
    ],
    keywords: <String>['刘海', '鬓角', '微卷', '中长发', '侧分'],
    barberScript: '颧骨比较突出，太阳穴和耳前留一点碎发，不要把两侧推得太干净。',
    silhouette: FaceSilhouette.diamond,
  ),
];

const List<HeadShapeProfile> headShapeProfiles = <HeadShapeProfile>[
  HeadShapeProfile(
    id: 'round',
    name: '圆头',
    tagline: '后脑饱满，重点在控制体积',
    traits: <String>[
      '侧面后脑呈自然圆弧',
      '头顶到后颈过渡顺滑',
      '头发一蓬就容易显头大',
    ],
    solutions: <String>[
      '后区不要堆太多层次，保留干净的圆弧',
      '后颈可以短，但边缘要收干净',
      '顶部做纹理、后区做顺向，避免整头一起蓬',
    ],
    avoid: <String>[
      '后脑再叠加蓬松粉，侧面会鼓成球',
      '全头厚层次同时炸开',
      '后颈留得太长又没有方向',
    ],
    barberScript: '我的后脑本身比较圆，后区不要打太蓬，按原来的圆弧修干净就好。',
    silhouette: HeadSilhouette.round,
  ),
  HeadShapeProfile(
    id: 'flat',
    name: '扁头',
    tagline: '后脑偏平，需要重建后区弧度',
    traits: <String>[
      '侧面后脑线条偏直，缺少圆弧',
      '仰头时后区容易显得空',
      '短发一剪短就暴露后脑形状',
    ],
    solutions: <String>[
      '后区保留重量与层次，不要一把推平',
      '后颈至少留 2-4cm，用发尾做出外轮廓',
      '吹风时后区发根向后上方托，必要时用少量发蜡撑住',
    ],
    avoid: <String>[
      '后颈高位渐变到贴头皮',
      '后区大面积打薄',
      '后脑完全顺贴、没有任何支撑',
    ],
    barberScript: '后脑比较平，后区帮我留一点长度和重量，做出圆弧，不要推太短。',
    silhouette: HeadSilhouette.flat,
  ),
  HeadShapeProfile(
    id: 'pointed',
    name: '尖头',
    tagline: '颅顶偏高偏尖，需要压住顶点',
    traits: <String>[
      '头顶中央有明显高点',
      '两侧相对窄，顶部容易尖',
      '头发一立就显头长',
    ],
    solutions: <String>[
      '顶部不要集中在一点堆高，分散纹理',
      '两侧保留一点宽度，平衡顶部',
      '刘海或侧分把视线从顶点移开',
    ],
    avoid: <String>[
      '中间高两边短的对称造型',
      '顶部大量发泥向上抓',
      '两侧推得过窄',
    ],
    barberScript: '头顶偏尖，顶部不要剪成中间高两边短，帮我把顶点分散一点。',
    silhouette: HeadSilhouette.pointed,
  ),
  HeadShapeProfile(
    id: 'wide',
    name: '宽头',
    tagline: '两侧偏宽，需要纵向拉长',
    traits: <String>[
      '正面头宽明显，两侧容易显方',
      '耳上区域头发一长就横向撑开',
      '头部重心偏低',
    ],
    solutions: <String>[
      '两侧收紧，耳上保持干净',
      '顶部增加纵向高度和纹理',
      '后区不要向两侧扩展，向下收',
    ],
    avoid: <String>[
      '两侧留厚、耳上形成横向块面',
      '中分且两侧蓬开',
      '顶部扁塌，让宽度更明显',
    ],
    barberScript: '头两侧比较宽，耳上帮我收紧，顶部留高度，整体往纵向拉。',
    silhouette: HeadSilhouette.wide,
  ),
  HeadShapeProfile(
    id: 'long',
    name: '长头',
    tagline: '前后偏长，需要补两侧与后区',
    traits: <String>[
      '侧面前后距离偏长',
      '后脑延伸感明显',
      '顶部再高会显头长',
    ],
    solutions: <String>[
      '顶部控制高度，改用纹理与方向感',
      '两侧与后区补一点体积',
      '刘海或侧分缩短正面视觉长度',
    ],
    avoid: <String>[
      '高耸的飞机头或高背头',
      '后颈留得过长又贴',
      '两侧剃得过窄',
    ],
    barberScript: '头型前后偏长，顶部不要太高，两侧和后区帮我补一点体积。',
    silhouette: HeadSilhouette.long,
  ),
  HeadShapeProfile(
    id: 'uneven',
    name: '偏头',
    tagline: '左右不完全对称，需要用分缝平衡',
    traits: <String>[
      '左右后脑或颧骨高度略有差异',
      '发旋位置偏一侧，头发自然倒向一边',
      '对称造型容易放大不对称',
    ],
    solutions: <String>[
      '用偏分代替死板中分，顺着发旋走',
      '较扁的一侧保留更多重量',
      '刘海做不对称长度，视觉上更平衡',
    ],
    avoid: <String>[
      '强行中分并压成完全对称',
      '两侧推同样高度却忽略头骨差异',
      '把所有头发向一个方向死压',
    ],
    barberScript: '我头型有点不对称，发旋偏这边，帮我用偏分顺着发旋修，不要完全对称。',
    silhouette: HeadSilhouette.uneven,
  ),
];

const List<TextureProfile> textureProfiles = <TextureProfile>[
  TextureProfile(
    id: 'fine',
    name: '细软塌',
    tagline: '发丝细、支撑弱，重点是发根',
    traits: <String>['头发容易贴头皮', '造型后 1-2 小时开始塌', '产品一多就显油'],
    care: <String>[
      '洗发后逆发根吹到全干，发根才有支撑',
      '发泥只用黄豆大小，先在手心完全乳化',
      '定型喷雾距 25cm，少量多次',
    ],
    avoid: <String>['湿发上产品', '厚重发蜡或发油', '护发素涂到发根'],
    silhouette: 'fine',
  ),
  TextureProfile(
    id: 'coarse',
    name: '粗硬多',
    tagline: '发丝粗、方向倔，重点是压服与软化',
    traits: <String>['头发容易横向炸开', '剪短后更硬更翘', '需要更长时间吹整'],
    care: <String>[
      '洗后用好梳理的护发素软化发丝',
      '吹风时风口向下，顺着发流压服',
      '选择延展性好的发泥或发霜，少量多次',
    ],
    avoid: <String>['干发直接硬压', '一次性抹大量产品', '两侧推得过短导致更炸'],
    silhouette: 'coarse',
  ),
  TextureProfile(
    id: 'curly',
    name: '自然卷',
    tagline: '卷度自带方向，重点是保湿与抓束',
    traits: <String>['干发容易毛躁', '卷度分布不均匀', '梳开就散、越搓越炸'],
    care: <String>[
      '湿发上弹力素，从发尾向上托抓',
      '用烘罩低温烘干，不要用手反复拨',
      '完全冷却后再抖松发根',
    ],
    avoid: <String>['干发用细齿梳', '高温近距离吹', '用力搓毛巾'],
    silhouette: 'curly',
  ),
  TextureProfile(
    id: 'thin',
    name: '发量偏少',
    tagline: '覆盖感不足，重点是层次与方向',
    traits: <String>['头皮容易透出', '分缝明显', '蓬松度难维持'],
    care: <String>[
      '避免过度打薄，保留外层重量',
      '分缝不要固定在一条线，定期换方向',
      '用蓬松粉只补发根，不要撒满全头',
    ],
    avoid: <String>['大面积推剪', '厚重产品压塌发根', '中分且贴头皮'],
    silhouette: 'thin',
  ),
  TextureProfile(
    id: 'damaged',
    name: '受损毛躁',
    tagline: '毛鳞片张开，重点是减少热损伤',
    traits: <String>['发尾干枯分叉', '染烫后容易断', '光泽不均'],
    care: <String>[
      '造型前喷隔热喷雾',
      '卷发棒温度控制在 160℃ 以下',
      '发尾用护发精油，避开发根',
    ],
    avoid: <String>['高温反复夹同一束', '湿发用力梳', '频繁漂染'],
    silhouette: 'damaged',
  ),
];

/// 通用细节清单：和具体发型无关，但决定成品是否干净。
const List<DetailStage> detailStages = <DetailStage>[
  DetailStage(
    id: 'prep',
    title: '开工前 5 分钟',
    subtitle: '先把条件和工具确认好，比事后补救省一半时间',
    points: <DetailPoint>[
      DetailPoint(
        title: '用干发判断长度，不要用湿发',
        why: '湿发会被拉长 1-2cm，剪完吹干才发现短了。',
        check: '干态下顶部最长发束能拉到目标位置，再决定是否修剪。',
      ),
      DetailPoint(
        title: '摸清发旋位置和倒向',
        why: '发旋决定头发自然往哪边走，逆着做会一直翘。',
        check: '手指插入头顶转一圈，找到头发分开的中心点并记住偏向。',
      ),
      DetailPoint(
        title: '照镜子确认左右发际线',
        why: '多数人的发际线并不对称，完全对称的造型反而显歪。',
        check: '正面拍照，对比两侧鬓角高度差，允许 0.5cm 内的差异。',
      ),
      DetailPoint(
        title: '工具放到伸手可及的位置',
        why: '造型中途找东西，头发会冷却或干掉，方向就散了。',
        check: '吹风机、梳子、夹子、产品、喷雾在同一平面排好。',
      ),
      DetailPoint(
        title: '手机后摄准备好',
        why: '后脑是自己看不到的区域，也是最容易翻车的地方。',
        check: '能拍到自己后脑的正面、侧面各一张。',
      ),
    ],
  ),
  DetailStage(
    id: 'wash',
    title: '洗护与擦干',
    subtitle: '头发的可塑性从这一步开始',
    points: <DetailPoint>[
      DetailPoint(
        title: '洗发水只洗头皮',
        why: '发尾本身不产油，反复搓洗会让毛鳞片受损。',
        check: '泡沫集中在头皮，发尾只带过 5 秒。',
      ),
      DetailPoint(
        title: '水温控制在温热不烫手',
        why: '过热的水会让头皮出油更快，也会让染后发色流失。',
        check: '手腕内侧试水不烫，冲洗时间 30-60 秒。',
      ),
      DetailPoint(
        title: '毛巾只按压不揉搓',
        why: '揉搓会让毛鳞片翘起，吹干后毛躁、打结。',
        check: '毛巾包住头发按压 20-30 秒，直到不滴水。',
      ),
      DetailPoint(
        title: '保留七成湿而不是全干',
        why: '微湿状态头发最容易被吹出方向，全干后只能靠高温重新塑形。',
        check: '手捏发束不滴水，但头顶仍有明显潮湿感。',
      ),
      DetailPoint(
        title: '护发素避开发根 3cm',
        why: '护发素留在头皮会压塌发根，还会让头皮发痒。',
        check: '只涂耳下到发尾，冲水后发根摸起来清爽。',
      ),
    ],
  ),
  DetailStage(
    id: 'blow',
    title: '吹风：先根后尾',
    subtitle: '80% 的轮廓在吹风阶段就决定了',
    points: <DetailPoint>[
      DetailPoint(
        title: '风口始终距头发 15cm',
        why: '太近会烫伤头皮，也会把头发吹成一个局部凹坑。',
        check: '手掌放在头发旁不觉得烫，风口不贴住发根。',
      ),
      DetailPoint(
        title: '先逆根吹支撑，再顺向收轮廓',
        why: '逆根让发根离开头皮，顺向让表面整齐，两者顺序不能反。',
        check: '松手后发根能立住 2-3 秒，表面没有横向飞发。',
      ),
      DetailPoint(
        title: '同一位置不要超过 3 秒',
        why: '持续高温会让局部头发过热变形，形成硬折。',
        check: '风口保持移动，用手背感受发丝温度不烫。',
      ),
      DetailPoint(
        title: '最后用冷风锁形 5 秒',
        why: '冷却能让氢键重新固定，卷度和高度都更持久。',
        check: '冷风后用手轻压，轮廓能回弹而不是塌下去。',
      ),
      DetailPoint(
        title: '后区一定要吹到',
        why: '后脑塌陷会让整个发型从侧面看没有精神。',
        check: '低头吹后区发根 15 秒，侧面对镜子看有圆弧。',
      ),
    ],
  ),
  DetailStage(
    id: 'part',
    title: '分区与夹子',
    subtitle: '分区越清楚，返工越少',
    points: <DetailPoint>[
      DetailPoint(
        title: '分区线跟着头骨走，不要硬拉直线',
        why: '头骨是弧面，硬拉直线会让一侧头发被拉长。',
        check: '分区线从发旋到耳上自然过渡，两侧对称。',
      ),
      DetailPoint(
        title: '夹子只夹发根附近',
        why: '夹在发尾会留下明显折痕，吹完也压不平。',
        check: '夹子距离发根 2-3cm，取下后没有深痕。',
      ),
      DetailPoint(
        title: '先做下层，再放上层',
        why: '上层头发会遮住下层，顺序反了就要重新夹。',
        check: '每一层完成后都能独立看到轮廓，再放下上层覆盖。',
      ),
      DetailPoint(
        title: '分区宽度不超过 4cm',
        why: '一束太厚，热风和产品都进不到内层。',
        check: '每束能被梳子轻松梳透，没有外层干、内层湿。',
      ),
      DetailPoint(
        title: '夹痕用少量水加吹风修复',
        why: '夹痕是头发被压出的折角，干发压不回去。',
        check: '喷 1-2 下水，吹 5 秒后折痕消失。',
      ),
    ],
  ),
  DetailStage(
    id: 'product',
    title: '产品与用量',
    subtitle: '少量多次永远比一次到位安全',
    points: <DetailPoint>[
      DetailPoint(
        title: '先在手心完全乳化',
        why: '没搓开的产品会以白块形式留在头发上。',
        check: '掌心只剩透明薄层，看不到白色膏体。',
      ),
      DetailPoint(
        title: '短发黄豆大小，中长发一颗葡萄',
        why: '用量超标会让头发结块、显油、塌根。',
        check: '第一次只用计划量的一半，不够再补。',
      ),
      DetailPoint(
        title: '从后区开始，前区最后',
        why: '前区最显眼，用剩余产品带过就够，避免过量。',
        check: '后区有支撑，前区只有很薄一层。',
      ),
      DetailPoint(
        title: '按压托抓，不要来回搓',
        why: '搓会把发丝揉乱，也会把产品推到头皮。',
        check: '手指插入发根向上托，表面没有搓出的毛躁。',
      ),
      DetailPoint(
        title: '喷雾距离 25-30cm',
        why: '太近会形成白色颗粒和局部僵硬。',
        check: '喷完没有白点，手指轻碰发束能回弹。',
      ),
    ],
  ),
  DetailStage(
    id: 'shape',
    title: '抓纹理与轮廓',
    subtitle: '纹理要有大小节奏，轮廓要干净',
    points: <DetailPoint>[
      DetailPoint(
        title: '发束大小不要一致',
        why: '均匀的发束看起来像刺猬，缺少自然感。',
        check: '相邻发束宽窄不同，方向略交错。',
      ),
      DetailPoint(
        title: '只捏发尾，不拉发根',
        why: '从根部拉起会让头发整片离开头皮。',
        check: '发根仍有空气感，发尾成束。',
      ),
      DetailPoint(
        title: '两侧压服，头顶留空气',
        why: '两侧干净能显脸小，头顶蓬松能拉比例。',
        check: '耳廓完整露出，正面头顶比两侧宽 1-2cm。',
      ),
      DetailPoint(
        title: '鬓角只收最外层 2-3 根',
        why: '全部向后压会露出头皮，也会显得刻意。',
        check: '鬓角自然贴合，仍保留细碎发丝。',
      ),
      DetailPoint(
        title: '每完成一个区域就退后看一眼',
        why: '贴太近会只看到局部，整体比例容易失衡。',
        check: '退后 1 米看正面、侧面各 3 秒。',
      ),
    ],
  ),
  DetailStage(
    id: 'finish',
    title: '定型与收尾',
    subtitle: '固定住，但不要固定死',
    points: <DetailPoint>[
      DetailPoint(
        title: '先整理好形状再喷',
        why: '喷雾是固定剂，不会帮你修正形状。',
        check: '喷之前轮廓已经满意，喷之后只做微调。',
      ),
      DetailPoint(
        title: '闭眼、屏住呼吸再喷',
        why: '喷雾进入眼睛或呼吸道会明显不适。',
        check: '喷完等 10 秒再睁眼，避免揉眼。',
      ),
      DetailPoint(
        title: '分区少量喷，不要全头猛喷',
        why: '过量会让头发僵硬、起白屑，第二天难洗。',
        check: '每个区域 1 秒，手指插入仍有活动空间。',
      ),
      DetailPoint(
        title: '360° 四角度检查',
        why: '正面好看不代表侧面和后脑成立。',
        check: '正面、左、右、后脑各拍一张，轮廓连续。',
      ),
      DetailPoint(
        title: '睡前不要带产品睡觉',
        why: '产品混着汗液会堵塞头皮，也会压出奇怪形状。',
        check: '当天用温水冲洗，至少把发根冲干净。',
      ),
    ],
  ),
];

const Map<String, String> _phaseStage = <String, String>{
  'assess': 'prep',
  'prepare': 'wash',
  'build': 'blow',
  'detail': 'shape',
  'finish': 'finish',
};

DetailStage? detailStageForPhase(CraftPhase phase) {
  final String? id = _phaseStage[phase.name];
  if (id == null) return null;
  for (final DetailStage stage in detailStages) {
    if (stage.id == id) return stage;
  }
  return null;
}

DetailStage? detailStageById(String id) {
  for (final DetailStage stage in detailStages) {
    if (stage.id == id) return stage;
  }
  return null;
}

FaceShapeProfile? faceShapeByName(String name) {
  for (final FaceShapeProfile item in faceShapeProfiles) {
    if (item.name == name) return item;
  }
  return null;
}

HeadShapeProfile? headShapeByName(String name) {
  for (final HeadShapeProfile item in headShapeProfiles) {
    if (item.name == name) return item;
  }
  return null;
}

TextureProfile? textureByName(String name) {
  for (final TextureProfile item in textureProfiles) {
    if (item.name == name) return item;
  }
  return null;
}

const List<String> faceShapeNames = <String>[
  '圆脸',
  '方脸',
  '长脸',
  '椭圆脸',
  '心形脸',
  '菱形脸',
  '不确定',
];

const List<String> headShapeNames = <String>[
  '圆头',
  '扁头',
  '尖头',
  '宽头',
  '长头',
  '偏头',
  '不确定',
];

const List<String> textureNames = <String>[
  '细软塌',
  '粗硬多',
  '自然卷',
  '发量偏少',
  '受损毛躁',
  '不确定',
];
