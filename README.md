---
AIGC:
    Label: "1"
    ContentProducer: 001191440300708461136T1XGW3
    ProduceID: c3040d704551dfa25d47107616a7e32f_76509cace6d011f1bfe1525400dc9a98
    ReservedCode1: 4GddykRz9KR/GXiWfFTlIyNmCyjLqcmwCgrqDBFVfSxwbW4d2yprhZtWhVCN+EfiDV4lF7kF6QtThLDchsZhga0JLEOpF2OOmxHy0018MBA6m5wF8xBMLYq/20XFXZgsx+tHtc+MjQE4O9pBpeJ86gT3+pxZu4mB883O6YYaCUjAUlZQLV+CHXIO/Es=
    ContentPropagator: 001191440300708461136T1XGW3
    PropagateID: c3040d704551dfa25d47107616a7e32f_76509cace6d011f1bfe1525400dc9a98
    ReservedCode2: 4GddykRz9KR/GXiWfFTlIyNmCyjLqcmwCgrqDBFVfSxwbW4d2yprhZtWhVCN+EfiDV4lF7kF6QtThLDchsZhga0JLEOpF2OOmxHy0018MBA6m5wF8xBMLYq/20XFXZgsx+tHtc+MjQE4O9pBpeJ86gT3+pxZu4mB883O6YYaCUjAUlZQLV+CHXIO/Es=
---

# dsh-fish-soul-patch

给 DSH 插件 [dsh-fish-soul](https://github.com/Britneycode/dsh-fish-soul) 打补丁的仓库：**不放上游源码**，只放「改哪一处、改成什么」的锚点数据和补丁脚本。一条命令把修好后的行为重新打回插件，上游升级后可以原样重放。

## 这是什么

- 一套**可重放的补丁**，不是 fork。仓库里没有上游代码，只有 `assets/*-hunks.json`（锚点：`old` 原文 → `new` 替换）和少量整文件投放模块。
- 补丁通过 `patch-fish-soul.mjs` 直接改本机已装的插件目录（默认 `~/.dsh/profiles/<profile>/node_modules/dsh-fish-soul`），每条改动行尾带标记，重复运行不会叠加。
- 幂等：跑第二遍判为「已打过」直接跳过；上游自己修好了判为「上游已实现」自动退役；上游改了代码导致锚点找不到判「漂移」并停手报错，不会瞎改。
- 鲸鱼侧（WhaleLauncher）另有一个脚本 `patch-whalegirl.mjs`，处理微信桥接相关的改动。

不做什么：不改配置文件 `~/.dsh/fish-soul-config.json`，不重启 DSH，不替代上游。

## 为什么需要它

上游 `dsh-fish-soul` 能力很强，但落到日常使用会碰到一批具体问题（下面每条都对应仓库里真实存在的补丁）：

- 微信群里没被点名，也当成在跟她说话；@了别人还要插一句。
- 群消息的回复被投到私聊；群标题显示成一串数字群号。
- 群里连发几条短消息，变成刷屏式多条回复，而不是合并成一次说完。
- 说了要发语音但没真发出去；有时把自己的语音当成对方发来的；声音状态（比如「嗓子哑」）被当成可以不发的理由。
- 表情只发静态图，发图失败就整张丢掉。
- 热更新后人格卡和记忆块掉线；上下文读不到时静默空跑。
- 主动开口会复读同一件事，还爱带「刚看到个 / 听说」这类交代来源的套话。
- 抖音私信发不出图、图文没有 BGM；刷到视频分享出去只有一行标题。

这些改动原先散落在 `node_modules` 里手工完成，而上游每次升级都会整体覆盖 `lib/`，改一次丢一次。所以把改动固化成「锚点 + 脚本」：升级后重跑一次，改动回来；上游自己修好了，补丁自动退役。

## 补丁做了什么

按主题归纳（编号与逐处明细见后文表格和 [docs/patches.md](docs/patches.md)）：

- **微信链路**：入站通道、出站通道、网关挂载全部补上；群回复按会话 id 严格比对，不再投错；群标题使用真实群名，带空格、符号也能匹配；群里就地改群设定。
- **点名判定**：把「这话冲谁说的」拆成两条通道 —— 被点名（引用、@、叫名字）与主动插话分开判定，@别人时默认不抢话。
- **语音**：段内任意位置的标记都认；点名叫语音时必须真发；全链路埋点，能查出某轮为什么没发出去。
- **表情与图片**：出站优先挑动图，静态图可换成动图；带标签的表情写法不再被当成文件名发出；两三个字的括号动作、看不懂的表情包不单独占一条消息。
- **上下文与记忆**：热更新后人格段与记忆块不掉线；上下文读不到就回捞持久存档；投影缓存自检并落日志。
- **主动开口**：同一件事 6 小时内不复读，按真实小时计间隔，理由做扰动；去掉交代来源的套话；语气收敛，括号内容只当神态。
- **抖音与分享**：私信带上图片与会话 id；刷到视频分享成原生卡片，并附上画面与热评。

## 快速开始

**前置条件**

- Node.js ≥ 22.5（见 `package.json` 的 `engines`）。
- 已安装 DSH 桌面端，并且已装好 `dsh-fish-soul` 插件（插件目录下有 `package.json`）。
- 只有鲸鱼侧补丁（W 系列）需要额外具备 WhaleLauncher 的安装目录；没装鲸鱼可以跳过 `patch-whalegirl.mjs`。

**克隆并打补丁**（PowerShell）

```powershell
git clone https://github.com/Moyxi-Team/dsh-fish-soul-patch.git "$env:USERPROFILE\.dsh\patches\dsh-fish-soul-patch"
cd "$env:USERPROFILE\.dsh\patches\dsh-fish-soul-patch"

# 1) 只读检查：不写文件，先看当前状态
node patch-fish-soul.mjs --check

# 2) 应用补丁（自动备份到 ~/.dsh/backup/fish-soul-patch-<时间戳>/）
node patch-fish-soul.mjs

# 3) 体检：版本、补丁在位情况、有无漂移
node tools\verify-install.mjs
```

鲸鱼侧（可选）：

```powershell
node patch-whalegirl.mjs --check
node patch-whalegirl.mjs
```

也可以用 npm 脚本：`npm run check` / `npm run patch` / `npm run verify` / `npm run audit`。注意 `patch` 与 `check` 会**连带跑鲸鱼侧**，没装鲸鱼时这两条会因找不到目录而报错，改用 `npm run check:whalegirl` 之类单侧命令或直接调脚本。

**生效**：补丁只改磁盘文件，**需要重启 DSH** 才加载。

插件目录默认自动探测 `~/.dsh/profiles/*/node_modules/dsh-fish-soul`；探测不到或有多个时用 `--root` 指定：

```powershell
node patch-fish-soul.mjs --root "D:\somewhere\node_modules\dsh-fish-soul"
```

## 用法

`patch-fish-soul.mjs`：

| 参数 | 作用 |
| --- | --- |
| （无参数） | 应用全部补丁 |
| `--check` | 只报告不写文件 |
| `--only <名字>` | 只跑某一组，名字见下方清单的 `--only` 列 |
| `--root <目录>` | 指定插件目录，跳过自动探测 |
| `--force` | 忽略「已打过」判断，按文件内容重算（会重写已有改动，谨慎） |

`patch-whalegirl.mjs`：同样支持 `--check` / `--only` / `--root`（也可用环境变量 `WHALEGIRL_ROOT`），另有 `--json` 输出机器可读结果。

**四种判定**，每次运行都会打印：

| 判定 | 含义 | 处理 |
| --- | --- | --- |
| `PATCHED` | 锚点命中，本次打上 | 正常 |
| `ALREADY` | 标记已在，跳过 | 正常，可反复运行 |
| `UPSTREAM` | 上游已原生实现 | 自动退役，无需维护 |
| `DRIFT` | 锚点找不到或出现多次 | 停手报错，需更新锚点（见「兼容性与升级」） |

`--check` 最后一行汇总形如：

```text
结果：改了 0 处，已打过 256 处，上游已实现 / 自动退役 2 段，漂移 0 处，失败 0 处
```

数字随上游版本与你本机的已打状态变化，**健康的标准是「漂移 0、失败 0」**。

## 补丁清单（P 系列，35 组）

`--only` 名字即下表的第二列。整组都幂等；标「整文件」的会连带投放 `assets/` 下的整份模块。

「主要文件」指被改到的**插件文件**（`node_modules/dsh-fish-soul/lib/…`），不是本仓库里的文件；整文件投放的源模块放在本仓库 `assets/`。每一处的具体锚点与改法见 [docs/patches.md](docs/patches.md)。

### 微信链路

| 编号 | `--only` | 作用 | 主要文件 |
| --- | --- | --- | --- |
| P7 | `wechat` | 微信 ↔ 人格记忆互通 | `lib/gateway.js`、`lib/soul-memory.js`、`lib/db.js` 等 |
| P8 | `wechat-pane` | 微信设置页 + 表情只发动图（整文件 `client.wechat.js`） | `lib/client.js`、`lib/stickers.js` |
| P9 | `wechat-transport` | 运输层：出站通道 / 入站口 / 网关挂载（整文件 `wechat-inbound.js`、`channels.wechat.js`） | `lib/gateway.js`、`lib/index.js` |
| P10 | `wechat-master` | 主人接管开关 + 静态表情换动图 + 面板状态 | `lib/config-schema.js`、`lib/gateway.js` |
| P13 | `wechat-groupname` | 群标题用真实群名，不再显示数字群号 | `lib/gateway.js` |
| P16 | `wechat-groupmatch` | 群名匹配归一化，带空格 / 符号也能对上 | `lib/gateway.js` |
| P17 | `wechat-services` | 面板看微信链路状态 + 一键拉起（整文件 `wechat-services.js`） | `lib/routes.js` |
| P20 | `wechat-consecutive` | 连发短消息合并成一次发言 | `lib/gateway.js` |
| P25a | `chatstrict` | 群回复被投到私聊：出站严格比对会话 id | `lib/gateway.js` |
| P25b | `wechat-groupset` | 微信群里就地改群设定（接话 / 备注） | `lib/behavior.js`、`lib/routes-v09.js` |
| P26 | `wechat-sameperson` | 跨群同备注算同一个人 + 群列表就地改设定 | `lib/db.js`、`lib/routes.js` |
| P34 | `addressing` | 点名判定拆成被点名 / 主动插话两条通道，@别人不再当成叫她 | `lib/addressing.js`（新建整份）、`lib/gateway.js` |

### 语音

| 编号 | `--only` | 作用 | 主要文件 |
| --- | --- | --- | --- |
| P15 | `wechat-voice` | 微信里也能发语音：标记 + 合成下发 | `lib/voice.js`、`lib/index.js` |
| P27 | `voice-sticker` | 语音 / 表情门控：段内标记都认，一轮只掷一次，点名要就豁免 | `lib/gateway.js`、`lib/index.js` |
| P28 | `voice-must` | 点名要语音时必须真发 | `lib/voice.js` |
| P29 | `voice-trace` | 语音链路埋点：能查为什么这轮没发出去 | `lib/voice.js`、`lib/gateway.js` |
| P30 | `voice-noecho` | 别把自己的语音当成对方发来的 | `lib/gateway.js` |
| P31 | `voice-noself` | 不拿「嗓子哑」这类声音状态推脱 | `lib/voice.js` |

### 表情与语气

| 编号 | `--only` | 作用 | 主要文件 |
| --- | --- | --- | --- |
| P1 | `meme` | 借 dsh-meme 的表情库（整文件 `meme-bridge.js`） | `lib/stickers.js`、`lib/gateway.js`、`lib/index.js` 等 |
| P11 | `behavior-tone` | 语气收敛，括号动作只当神态 | `lib/behavior.js` |
| P12 | `anti-template` | 去掉「刚看到个 / 听说」这类交代来源的套话 | `lib/behavior.js`、`lib/social.js` |
| P21 | `sticker-tagged-img` | 带标签的表情写法不再被当文件名发出 | `lib/stickers.js` |
| P22 | `sticker-action` | 短括号动作、看不懂的表情包不单独发一条 | `lib/behavior.js`、`lib/index.js` |
| P23 | `acp-strip` | 内核压缩记账提示漏进正文时剥掉 | `lib/behavior.js` |
| P24 | `send-chance` | 语音 / 表情发送概率统一走配置，小数与百分比都认 | `lib/config-schema.js`、`lib/voice.js`、`lib/stickers.js` |

### 上下文与记忆

| 编号 | `--only` | 作用 | 主要文件 |
| --- | --- | --- | --- |
| P3 | `remount` | 热更新后人格卡 + 记忆块掉线 | `lib/index.js` |
| P32 | `ctx-recall` | 上下文读不到就回捞持久存档，不静默空跑 | `lib/index.js` |
| P33 | `ctx-selfcheck` | 上下文投影缓存自检并落日志 | `lib/index.js` |

### 主动开口

| 编号 | `--only` | 作用 | 主要文件 |
| --- | --- | --- | --- |
| P18 | `proactive-norepeat` | 不复读：6 小时守卫 + 按真实小时计间隔 + 理由扰动 | `lib/life.js`、`lib/gateway.js` |
| P14 | `moments` | 朋友圈：dsh 出文案，鲸鱼只负责点发表（整文件 `moments.js`） | `lib/index.js` |

### 抖音与分享

| 编号 | `--only` | 作用 | 主要文件 |
| --- | --- | --- | --- |
| P2 | `douyin` | 回评论发不出 / 图文无 BGM | `lib/douyin-social.js` |
| P4 | `plugins` | 设置 → 系统 → 已装插件（整文件 `plugins-route.js`） | `lib/client.js`、`lib/routes.js` |
| P5 | `dm` | 主动给互关好友发私信（整文件 `douyin-proactive.js`） | `lib/douyin-social.js`、`lib/douyin-http.js` 等 |
| P6 | `share` | 刷到有意思的分享成视频卡片 | `lib/douyin-browse.js`、`lib/life.js` |
| P19 | `share-talking` | 分享时带上画面与热评，别只丢标题 | `lib/browse.js`、`lib/douyin-browse.js` |

> 逐处的目标文件、改动内容、上游接管判定与锚点原文，见 [docs/patches.md](docs/patches.md)（由 `tools/gen-patch-docs.mjs` 根据 `assets/*-hunks.json` 生成，请勿手改）。

## 鲸鱼侧补丁（W 系列，21 组）

`patch-whalegirl.mjs` 处理 WhaleLauncher（鲸鱼 / WhaleGirl 桥）一侧的微信链路。鲸鱼更新会整体替换 `src/http/routes/bridge.js` 与 `bridge/` 下的 Python 文件，所以这些改动同样固化成锚点。改动全部落在 WhaleLauncher 安装目录内，`--root` 或环境变量 `WHALEGIRL_ROOT` 指定该目录。

| 编号 | `--only` | 作用 |
| --- | --- | --- |
| W1 | `forward` | 微信入站转发给 dsh-fish-soul，桥本身不插嘴 |
| W2 | `outbound` | 给 dsh 的微信出站开本地口（127.0.0.1:8899） |
| W3 | `probe` | 清掉编码探测残留字符，避免单会话永久堵死 |
| W4 | `voicelocal` | 语音走本地合成 |
| W5 | `residue` | 点了发送但没生效时不把正文留成草稿 |
| W6 | `image` | dsh 发图 / 发表情时桥里真把图贴出去 |
| W7 | `chatname` | 入站消息带上会话名（群名 / 好友备注） |
| W9 | `uifallback` | 微信图片取不到时，不再靠界面「碰运气找气泡」 |
| W10 | `mediafix` | 表情包识别失败先重试一次，仍失败给占位提示，不再「发了表情没人接」 |
| W11 | `wxsquash` | 会话名比对前先剥零宽字符 |
| W12 | `voicechat` | 前台切不过去时私聊语音改走后台通道，不再一上来就报 `local:no-chat` |
| W13 | `chatcanon` | 显示名 / 内核哈希标识反查回真实会话 id |
| W14 | `imgconfirm` | 回读本地消息库最新一条，别把已发出的图判成「未确认」 |
| W15 | `chatexact` | 名称反查只做精确相等（容忍零宽差异），去掉子串误判 |
| W16 | `aliasremark` | 备注夹着零宽字符时仍能对上会话，避免私聊发错人 / 发不出 |
| W17 | `voicedevcap` | 私聊语音「发出去了但是空的」：录音设备守卫 |
| W18 | `moments` | 朋友圈外部发布接口 |
| W19 | `chatstrict` | 群回复误投私聊：会话定位只认主名、出站严格比对会话 id |
| W20 | `voiceid` | 语音只认会话 id，不允许成员名冒充群会话 |
| W21 | `imgfgretry` | 抢不到前台不再整张丢图 |
| W22 | `voicefg` | 「按住说话」真落在微信上，不假报已发出 |

编号跳过 W8（该组已不存在）。

## 配置说明

配置文件是 `~/.dsh/fish-soul-config.json`，**补丁不读也不改它**；面板里没有开关的项只能改 JSON，改完重启 DSH 生效。常用项如下（默认值取自插件自带的 `lib/config-schema.js` 与 `lib/addressing.js` 的判定逻辑，不是本仓库生成）：

| 键 | 默认 | 作用 |
| --- | --- | --- |
| `stickers.sendChance` | `0.15` | 每轮允许发表情的概率，调低就不刷屏 |
| `voice.chance` | `0.25` | 每轮发语音的概率，掷不中就打字 |
| `wechat.interject.chance` | `0.05` | 微信群里主动插话的概率 |
| `wechat.interject.maxPerHour` | `3` | 插话每小时上限 |
| `wechat.interject.cooldownMinutes` | `15` | 插话冷却（分钟）；写 `cooldownSeconds` 时以秒为准 |
| `wechat.stickerAnimatedFirst` | `true` | 出站挑表情时先在动图里挑 |
| `wechat.stickerAnimatedStrict` | `false` | 挑不到动图就不发（宁可没有也不发静态） |
| `wechat.stickerOutboundSwap` | `false` | 出站把静态图换成真动图 |
| `wechat.masterTakeover` | `true` | 主人私聊是否由 soul 接管 |
| `wechat.moments.enabled` | `false` | 朋友圈自动发表（`perDay` / `minGapMinutes` / `withImage` 一并控制） |
| `proactive.activeHours` | `[8, 24]` | 主动开口的活跃时段 |
| `addressing.enabled` | `true` | 点名判定总开关（写在顶层或 `wechat.addressing` 均可） |
| `addressing.atStrict` | `true` | 只有 @ 她才算叫她 |
| `addressing.nameMatch` | `"token"` | 名字怎么认：`token` 两个字以上算在叫她、`any` 老式包含匹配、`off` 完全不认名字 |
| `addressing.atAllCountsAsSelf` | `false` | @所有人 是否算叫她 |
| `addressing.replyToSelfCounts` | `true` | 引用她的消息算叫她 |
| `addressing.closeFollowOnOtherAt` | `true` | @别人之后紧跟的一句不抢话 |
| `addressing.interject.skipWhenAtOther` | `true` | @别人时跳过主动插话 |
| `addressing.interject.skipWhenAtAll` | `false` | @所有人 时跳过插话 |
| `addressing.interject.skipQuickExchange` | `true` | 一问一答接力中不插话 |

注意：`addressing` 段的插话键名写 `inject` 也能被识别（判定函数两种都读）；`nameMatch` 调成 `"off"` 会连正常叫名字也不接，别随手关。

## 兼容性与升级

- **实测基线**：本仓库当前验证于 `dsh-fish-soul@0.18.8`（`--check` 漂移 0、失败 0，`tools/verify-install.mjs` 判定健康）。
- **对更新版本的核查**：`reports/upstream-compatibility.md` 由 `audit-upstream.mjs` 对着 npm 最新版生成，是**带日期与版本号的快照**，不是承诺。当前快照（`0.18.22`）结论：可退役 10 处、仍需 127 处、漂移 15 处 —— 也就是说升到该版本需要先更新这批锚点再跑补丁。
- 快照**不会自动更新**：仓库目前没有 CI，需要时手动跑 `node audit-upstream.mjs`（可加 `--explain` 看漂移原因），结果写回 `reports/upstream-compatibility.md`。

**升级流程**

1. 升级插件后先 `node patch-fish-soul.mjs --check`，不要直接跑应用。
2. 看汇总：`漂移 0、失败 0` 就直接应用；有 `UPSTREAM` 是好事（上游自己修好了，该处退役）。
3. 有 `DRIFT` 时：用 `node audit-upstream.mjs --from <插件目录> --explain` 看上游把这段改成了什么，把 `assets/<组>-hunks.json` 里对应条目的 `old` 换成上游新原文（必须唯一）、`new` 跟着调，再重跑。
4. 应用后复查 `--check` 与 `node tools/verify-install.mjs`，然后重启 DSH。

**漂移与失败的区别**：`DRIFT` 是「锚点对不上」（上游挪了代码），停手不改；`失败` 是脚本自身出错（如 `old` 在文件里出现多次、资产文件缺失），同样不该忽略。

**回滚**：每次应用都会把原文件备份到 `~/.dsh/backup/fish-soul-patch-<时间戳>/`（鲸鱼侧是 `~/.dsh/backup/whalegirl-patch-<时间戳>/`），把备份拷回插件目录再重启即可。

## 常见问题

**补丁跑成功但行为没变**

先确认三点：① 是否重启过 DSH（补丁只改磁盘文件）；② 打的是不是正在运行的那个 `profiles/*`（多个 profile 时用 `--root` 指定）；③ 插件是否被重新安装或升级覆盖过（重跑 `node patch-fish-soul.mjs` 再 `node tools/verify-install.mjs`）。

**面板显示链路未在线 / 端口连不上**

微信入站是 `11233`、出站本地口是 `8899`（由 W2 补丁打开）。检查顺序：DSH 是否在跑 → `patch-whalegirl.mjs --check` 是否显示桥的改动都在 → WhaleLauncher 是否启动 → 端口是否被别的进程占用。群消息不进、或发出去了对方收不到，多半是入站转发或出站口其中一端没生效。

**升级后改动全丢了**

正常现象：上游升级整体覆盖 `lib/`。重新跑 `node patch-fish-soul.mjs` 即可（幂等，已打过的地方自动跳过）；如果有 `DRIFT`，按「兼容性与升级」更新锚点。

**`--check` 报漂移，但我只想让功能先回来**

`--force` 能绕过「已打过」判断重算，但**不能**修复锚点缺失，遇到漂移仍会失败。正确做法是更新锚点，再应用。

**鲸鱼脚本报「没找到 WhaleLauncher 安装目录」**

说明本机没有鲸鱼的安装目录（需同时包含 `src/http/routes/bridge.js` 与 `bridge/app.py`）。没装鲸鱼就跳过这个脚本；装了但路径特殊，用 `--root` 或 `WHALEGIRL_ROOT` 指定。

## 仓库结构

```text
patch-fish-soul.mjs        # 插件侧补丁器（P1–P34）
patch-whalegirl.mjs        # 鲸鱼侧补丁器（W1–W22）
audit-upstream.mjs         # 对着上游某个版本体检：可退役 / 仍需 / 漂移
assets/                    # 锚点数据（*-hunks.json）与整文件投放模块（*.js / *.py）
docs/patches.md            # 逐处补丁清单（自动生成）
reports/                   # 上游兼容性快照（自动生成）
LICENSE                    # MIT 许可证全文（Copyright (c) 2026 Moyxi-Team）
tools/gen-patch-docs.mjs   # 生成 docs/patches.md
tools/verify-install.mjs   # 安装体检：版本一致性 + 补丁在位 + 漂移
tools/verify-meme-*.mjs    # 表情桥一致性检查
services/                  # Windows 自启与守护脚本存档（DSH 根目录走 %DSH_ROOT%，组件路径走各自环境变量）
```

`services/` 下的脚本不再写死用户目录：DSH 配置根按 `%DSH_ROOT%` 环境变量解析，未设置时回退 `%USERPROFILE%\.dsh`（`boot-hooks.mjs` 用 `process.env.DSH_ROOT || path.join(os.homedir(), '.dsh')`）。仍与具体机器相关的只剩组件路径（`WechatAgent` / `WhaleGirl` 安装目录、SnowLuma、`dsh-runtimes` 里的 node 等），逐项清单见 [services/README.md](services/README.md) 第六节。

## 文档

- [docs/patches.md](docs/patches.md)：每一处补丁的锚点名、目标文件、改动说明、上游接管判定，以及锚点原文。
- [CHANGELOG.md](CHANGELOG.md)：改动记录。
- [reports/upstream-compatibility.md](reports/upstream-compatibility.md)：最近一次上游体检结果（含版本号与日期）。

维护约定：增删锚点改 `assets/<组>-hunks.json` 后重跑 `node tools/gen-patch-docs.mjs`；改 `assets/plugins-route.js` 要同步升脚本里的 `PLUGINS_ROUTE_VER`。

## 致谢与许可

- 上游插件：[Britneycode/dsh-fish-soul](https://github.com/Britneycode/dsh-fish-soul)（MIT）。本仓库不含上游源码，只提供补丁数据与脚本；使用与分发上游代码请遵循上游许可。
- 本仓库以 [LICENSE](LICENSE) 发布：标准 **MIT** 许可证全文，版权行 `Copyright (c) 2026 Moyxi-Team`；`package.json` 的 `license` 字段同为 `MIT`，两者一致。
*（内容由AI生成，仅供参考）*
