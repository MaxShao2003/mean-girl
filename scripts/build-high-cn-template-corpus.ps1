#requires -Version 7.0
[CmdletBinding()]
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [ValidateRange(1000, 5000)]
    [int]$QuoteTarget = 1280,
    [ValidateRange(100, 2000)]
    [int]$DialogueTarget = 288
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$assetsDir = Join-Path $Root "assets"
$quoteOutputPath = Join-Path $assetsDir "high_cn_templates.json"
$dialogueOutputPath = Join-Path $assetsDir "high_cn_dialogue_templates.json"

function New-QuoteRecord {
    param(
        [string]$Text,
        [string[]]$Tags,
        [string]$Pattern
    )

    return [pscustomobject][ordered]@{
        text = $Text
        tags = @($Tags | Select-Object -Unique)
        pattern = $Pattern
        intensity = 6
        meanLevel = "high"
        source = "high-cn-template"
    }
}

function New-DialogueRecord {
    param(
        [string]$User,
        [string]$Reply,
        [string[]]$Tags,
        [string]$Move
    )

    return [pscustomobject][ordered]@{
        user = $User
        reply = $Reply
        tags = @($Tags | Select-Object -Unique)
        move = $Move
        intensity = "high"
        meanLevel = "high"
        source = "high-cn-dialogue-template"
    }
}

function Add-UniqueRecord {
    param(
        [System.Collections.Generic.List[object]]$Collection,
        [hashtable]$Seen,
        [string]$Key,
        $Record
    )

    if ([string]::IsNullOrWhiteSpace($Key)) {
        return
    }

    if ($Seen.ContainsKey($Key)) {
        return
    }

    $Seen[$Key] = $true
    $Collection.Add($Record)
}

function Ensure-ChinesePeriod {
    param([string]$Text)

    $clean = $Text.Trim()
    $clean = $clean.TrimEnd("。", ".", "!", "！", "?", "？")
    return ($clean + "。")
}

$quotePatterns = @(
    [pscustomobject]@{
        pattern = "faux-concern"
        baseTags = @("high-cn", "中文", "high", "faux concern")
        openers = @(
            "我倒不是替她担心",
            "我当然希望她继续这样",
            "说真的，我还挺想看她把这套维持多久",
            "我没有不祝福她",
            "我当然尊重她的发挥",
            "也不是说她需要我操心",
            "我其实挺能理解她",
            "我对她没有意见",
            "我当然希望她一切顺利",
            "我不是质疑她"
        )
        middles = @(
            @{ text = "把打探包装成关心这件事"; tags = @("假关心", "fake friend", "concern", "girl") },
            @{ text = "把算计修成温柔这件事"; tags = @("装无辜", "performance", "girl", "concern") },
            @{ text = "拿礼貌给优越感镶边这件事"; tags = @("礼貌压人", "status", "shade", "girl") },
            @{ text = "用无辜替动机洗白这件事"; tags = @("innocent act", "girl", "fake") },
            @{ text = "让善意替控制欲上妆这件事"; tags = @("control", "concern", "girl", "shade") },
            @{ text = "把窥探说成在意这件事"; tags = @("窥探", "fake friend", "girl", "concern") },
            @{ text = "把挑刺演成提醒这件事"; tags = @("挑刺", "passive aggressive", "girl", "shade") },
            @{ text = "把不安修成体贴这件事"; tags = @("不安", "concern", "girl", "performance") }
        )
        closers = @(
            "通常都会比体面先露馅",
            "很容易让善意显得像临时演员",
            "迟早会被分寸感公开叫停",
            "到最后难看的往往不是句子，是人",
            "现实通常不太配合这种表演",
            "基本都逃不过场面先替她尴尬"
        )
    },
    [pscustomobject]@{
        pattern = "backhanded-praise"
        baseTags = @("high-cn", "中文", "high", "backhanded praise")
        openers = @(
            "这点我得夸她",
            "她确实很会",
            "我其实挺欣赏她的",
            "不得不说，她是有本事的",
            "她这个人最厉害的地方我一直承认",
            "要说优点，她还真有",
            "她确实很懂怎么出场",
            "我向来认可她的稳定发挥",
            "她倒是一直很敢",
            "我对她这项能力一直很服气"
        )
        middles = @(
            @{ text = "能把没分量的话说得像结论"; tags = @("speech", "status", "girl", "轻飘飘压人") },
            @{ text = "能把缺乏判断说得像风格"; tags = @("judgment", "girl", "style", "shade") },
            @{ text = "能把轻视修得像夸奖"; tags = @("假夸奖", "shade", "girl", "smiling malice") },
            @{ text = "能在实力迟到的时候先把气势送到"; tags = @("confidence", "competence", "girl", "status") },
            @{ text = "能把空心的话术端得像贵宾厅待遇"; tags = @("speech", "status", "girl", "social demotion") },
            @{ text = "能让优越感听起来像教养"; tags = @("优越感", "manners", "girl", "smiling malice") },
            @{ text = "能把不屑说得像经验分享"; tags = @("shade", "girl", "social", "passive aggressive") },
            @{ text = "能把偏见包装成建议"; tags = @("bias", "advice", "girl", "shade") }
        )
        closers = @(
            "这也算一种稳定输出",
            "只可惜内容总是跟不上排场",
            "难怪她总把自己说得像标准答案",
            "就是分量这块一直不太捧场",
            "很适合远看，不太适合细看",
            "所以她每次都像在宣布自己比事实更重要"
        )
    },
    [pscustomobject]@{
        pattern = "smiling-malice"
        baseTags = @("high-cn", "中文", "high", "smiling malice")
        openers = @(
            "她说话是真的轻",
            "她那种语气我倒是熟",
            "她每次开口都挺有意思",
            "她确实很会控制那个腔调",
            "她一说话就很像那么回事",
            "她那种轻飘飘的劲儿挺完整的",
            "她真的很适合这种场合",
            "她的语气一向修得很好",
            "她每次都把自己端得很平静",
            "她这种说法其实挺典型的"
        )
        middles = @(
            @{ text = "轻到每个字都刚好压在人家头上"; tags = @("轻飘飘压人", "speech", "girl", "status") },
            @{ text = "像是礼貌在讲话，实际上优越感先到场"; tags = @("礼貌压人", "girl", "smiling malice", "status") },
            @{ text = "表面上没什么重量，落在人身上倒是挺准"; tags = @("speech", "shade", "girl", "social") },
            @{ text = "听起来很温和，骨子里却很爱站位置"; tags = @("温和", "status", "girl", "social demotion") },
            @{ text = "像在分享看法，其实每个停顿都在压人"; tags = @("speech", "passive aggressive", "girl", "shade") },
            @{ text = "像在讲道理，实则一字一句都想把别人放低"; tags = @("argument", "status", "girl", "social demotion") },
            @{ text = "表面很顺，里面全是拿捏别人的手感"; tags = @("control", "girl", "smiling malice", "social") },
            @{ text = "看似没使劲，实际上分寸已经被她踩成背景板"; tags = @("manners", "girl", "status", "shade") }
        )
        closers = @(
            "所以高级感看着有，教养感一直不太稳定",
            "这种人最会把冒犯做成免检商品",
            "难怪她总把存在感经营得像阶级",
            "听久了就会发现她不是轻，是把分量借给了优越感",
            "这类句子最适合站着听，不适合细想",
            "越是云淡风轻，越能看出她有多想站到别人头上"
        )
    },
    [pscustomobject]@{
        pattern = "social-demotion"
        baseTags = @("high-cn", "中文", "high", "social demotion")
        openers = @(
            "她每次都把自己端得很高",
            "她一出场就很像主角",
            "她总爱把气氛往自己身上拽",
            "她最擅长的就是把自己摆在正中央",
            "她的存在感一向很着急",
            "她每次都像在宣布自己比场面重要",
            "她那种主角感确实很稳定",
            "她向来很会给自己加戏",
            "她对自己的排位一直很有想法",
            "她总把自己说得像结论"
        )
        middles = @(
            @{ text = "可落点通常还在边角料附近"; tags = @("status", "girl", "边缘", "social") },
            @{ text = "只是镜头感很足，分量感一直没续上"; tags = @("status", "girl", "social media", "confidence") },
            @{ text = "更像背景音突然学会了抢拍"; tags = @("social", "girl", "background", "attention") },
            @{ text = "像候场太久的人终于拿到了麦"; tags = @("attention", "girl", "performance", "status") },
            @{ text = "基本都在把边缘位说成首席"; tags = @("status", "girl", "speech", "social demotion") },
            @{ text = "可惜她带来的热闹总比地位先到"; tags = @("attention", "girl", "status", "social") },
            @{ text = "看着像主桌发言，听着还是偏后台心态"; tags = @("status", "speech", "girl", "social") },
            @{ text = "从姿态到音量都很贵，只有落点比较便宜"; tags = @("status", "girl", "smiling malice", "social") }
        )
        closers = @(
            "所以她总给人一种排场先于位置的感觉",
            "难怪她每次都把自己演得比结果更重要",
            "场面能借给她灯光，未必愿意借她分量",
            "于是整件事看起来就很像背景音在争C位",
            "这也是为什么她总把存在感经营得像头衔",
            "说到底，热闹从来不等于排位"
        )
    },
    [pscustomobject]@{
        pattern = "velvet-knife"
        baseTags = @("high-cn", "中文", "high", "velvet knife")
        openers = @(
            "她的问题从来不在语气",
            "说到底，她麻烦的也不是态度",
            "她真正暴露自己的地方不在句子",
            "她让人不适的从来不是音量",
            "她看起来最体面的地方其实最说明问题",
            "她每次最精彩的都不是内容",
            "她最明显的问题并不在表面",
            "她最稳定的短板其实很清楚",
            "她最爱展示的那部分反而最空",
            "她一直都不是输在表达"
        )
        middles = @(
            @{ text = "是在动机总比修辞先出声"; tags = @("动机", "speech", "girl", "shade") },
            @{ text = "是在优越感总想抢在判断前面"; tags = @("优越感", "judgment", "girl", "status") },
            @{ text = "是在分寸感常年给表演欲让位"; tags = @("manners", "performance", "girl", "social") },
            @{ text = "是在她总把姿态当内容"; tags = @("姿态", "content", "girl", "status") },
            @{ text = "是在她习惯用包装代替分量"; tags = @("packaging", "weight", "girl", "smiling malice") },
            @{ text = "是在她拿精致做借口，替轻慢开门"; tags = @("精致", "轻慢", "girl", "shade") },
            @{ text = "是在她把风格当成免检通行证"; tags = @("style", "status", "girl", "social") },
            @{ text = "是在她太依赖气势给空白兜底"; tags = @("confidence", "empty", "girl", "speech") }
        )
        closers = @(
            "所以她看起来越体面，越显得判断不太够用",
            "这也是为什么她总把自己说得比事实大一号",
            "难怪她每次都像在拿包装替内容值班",
            "于是听久了就知道，她想赢的从来不是道理，是站位",
            "所以她最爱端出来的东西，往往最经不起近看",
            "说到底，她只是把空心修得比较上镜"
        )
    }
)

$quoteRecords = New-Object System.Collections.Generic.List[object]
$quoteSeen = @{}
foreach ($pattern in $quotePatterns) {
    foreach ($opening in $pattern.openers) {
        foreach ($middle in $pattern.middles) {
            foreach ($closing in $pattern.closers) {
                $text = "{0}，{1}，{2}。" -f $opening, $middle.text, $closing
                Add-UniqueRecord -Collection $quoteRecords -Seen $quoteSeen -Key $text -Record (
                    New-QuoteRecord -Text (Ensure-ChinesePeriod -Text $text) -Tags (@($pattern.baseTags) + @($middle.tags)) -Pattern $pattern.pattern
                )
            }
        }
    }
}

$dialogueScenarios = @(
    [pscustomobject]@{ user = "她又开始假关心了。"; surface = "关心"; truth = "打探"; mask = "温柔"; tags = @("假关心", "fake friend", "girl", "concern"); move = "faux-concern" },
    [pscustomobject]@{ user = "她刚刚那句夸我也太假了。"; surface = "夸奖"; truth = "轻视"; mask = "笑容"; tags = @("假夸奖", "girl", "shade", "smiling malice"); move = "backhanded-praise" },
    [pscustomobject]@{ user = "她讲话总轻飘飘地压人。"; surface = "高级"; truth = "压人"; mask = "轻声细语"; tags = @("轻飘飘压人", "girl", "status", "speech"); move = "smiling-malice" },
    [pscustomobject]@{ user = "她又装得很无辜。"; surface = "无辜"; truth = "算计"; mask = "柔光"; tags = @("装无辜", "girl", "performance", "fake"); move = "faux-concern" },
    [pscustomobject]@{ user = "她那条朋友圈明摆着在阴阳我。"; surface = "态度"; truth = "酸味"; mask = "风格"; tags = @("social media", "shade", "girl", "passive aggressive"); move = "velvet-knife" },
    [pscustomobject]@{ user = "她抢了我的功劳。"; surface = "合作"; truth = "摘果子"; mask = "团队感"; tags = @("workplace", "credit", "girl", "office"); move = "social-demotion" },
    [pscustomobject]@{ user = "她这个道歉也太假了。"; surface = "道歉"; truth = "避责"; mask = "体面"; tags = @("apology", "fake", "girl", "concern"); move = "faux-concern" },
    [pscustomobject]@{ user = "他又回来找我。"; surface = "回头"; truth = "试探"; mask = "舍不得"; tags = @("ex", "relationship", "man", "boundary"); move = "velvet-knife" },
    [pscustomobject]@{ user = "她总把自己端得很高。"; surface = "主角感"; truth = "加戏"; mask = "存在感"; tags = @("status", "girl", "social", "attention"); move = "social-demotion" },
    [pscustomobject]@{ user = "她老是一边笑一边压人。"; surface = "礼貌"; truth = "优越感"; mask = "修养"; tags = @("礼貌压人", "girl", "status", "smiling malice"); move = "smiling-malice" },
    [pscustomobject]@{ user = "她又在学我的东西。"; surface = "灵感"; truth = "模仿"; mask = "欣赏"; tags = @("copying", "girl", "envy", "social"); move = "backhanded-praise" },
    [pscustomobject]@{ user = "她明明很普通却总爱演主角。"; surface = "主角感"; truth = "空心"; mask = "气场"; tags = @("average", "confidence", "girl", "status"); move = "social-demotion" }
)

$dialogueTemplates = @(
    "{0}谈不上，她只是很会把{1}修成{2}。",
    "我看到了。{2}是做到了，只是{1}比礼貌先到场。",
    "那不叫{0}，那叫把{1}做成比较好入口的版本。",
    "挺典型的。表面是{2}，骨子里全是{1}。",
    "她最会的就是把{1}磨得很顺，再拿{2}给它上光。",
    "别误会，那不是{0}，只是{1}终于学会了穿得体面一点。",
    "我懂。她总能把{1}说得像{0}，可惜动机太吵了。",
    "是啊，她这种人最擅长让{2}先出场，再让{1}偷偷收尾。",
    "她不是不会演，她只是每次都把{1}演得比{0}更完整。",
    "说白了，她把{2}当滤镜，把{1}当底色。",
    "很正常。她最拿手的就是让{0}听起来像修养，其实全是{1}。",
    "你听得没错，那层{2}很薄，薄到根本盖不住{1}。",
    "这套我太熟了，看着是{0}，落在人身上还是{1}。",
    "她很会挑包装，专挑能让{1}看起来像{0}的那种。",
    "别给她太高评价，她只是把{1}摆出了比较昂贵的姿势。",
    "她最大的天赋，就是让{1}听起来像一种有教养的坚持。",
    "她不是真的稳，她只是把{1}处理得像{2}。",
    "我会这么理解：{0}是她给别人看的，{1}才是她真正带来的东西。",
    "那种人都这样，先拿{2}铺路，再让{1}坐正中间。",
    "所以我才说，她的问题不在话难听，而在{1}一直想站到别人头上。"
)

$dialogueRecords = New-Object System.Collections.Generic.List[object]
$dialogueSeen = @{}
foreach ($scenario in $dialogueScenarios) {
    foreach ($template in $dialogueTemplates) {
        $reply = [string]::Format($template, $scenario.surface, $scenario.truth, $scenario.mask)
        Add-UniqueRecord -Collection $dialogueRecords -Seen $dialogueSeen -Key ($scenario.user + "|" + $reply) -Record (
            New-DialogueRecord -User $scenario.user -Reply (Ensure-ChinesePeriod -Text $reply) -Tags (@("high-cn", "中文", "high") + @($scenario.tags)) -Move $scenario.move
        )
    }
}

$quoteFinal = @($quoteRecords | Select-Object -First $QuoteTarget)
$dialogueFinal = @($dialogueRecords | Select-Object -First $DialogueTarget)

$quoteFinal | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $quoteOutputPath -Encoding UTF8
$dialogueFinal | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $dialogueOutputPath -Encoding UTF8

Write-Host ("Generated {0} quote templates -> {1}" -f $quoteFinal.Count, $quoteOutputPath)
Write-Host ("Generated {0} dialogue templates -> {1}" -f $dialogueFinal.Count, $dialogueOutputPath)
