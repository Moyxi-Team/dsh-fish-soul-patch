## 未编号（2026-11-24）：补上 `--check` 的整文件盲点、清掉 AI 标注残留

**症状**：`--check` 常年报「漂移 0、失败 0」，但 P8（`wechat-pane`）的整文件投放这一支其实只打印一句「会写 `lib/client.wechat.js`」，从没给 `drifted` 加 1 —— `lib/client.wechat.js` 这一处等于游离在漂移统计之外。另外几份文档头部还挂着 AI 生成声明的元数据块，尾部挂着一到两行「内容由 AI 生成，仅供参考」尾注。

**根因**：
1. P8 判的是「安装目录里的文件是否与仓库模板 `assets/client.wechat.js` 逐字相同」。可这个文件投下去之后，还会被别的组继续打锚点（`assets/wechat-sameperson-hunks.json` 的群设定两处），于是装过的机器永远「不一致」；既不敢判漂移（会误报），就退化成了只打印不计数的死胡同。
2. 文档里那套 AI 生成声明是历史编辑时手工贴上去的，两个生成器（`audit-upstream.mjs`、`tools/gen-patch-docs.mjs`）都不产出这些字样，所以重生成也不会自己消失。

**改动**：

| 位置 | 改了什么 |
| --- | --- |
| `patch-fish-soul.mjs` · 新增 `replayClientWechat()` | 扫 `assets/*.json`，把所有以 `lib/client.wechat.js` 为目标的锚点重放到模板上（按模板换行风格 `fit`，逐条扫到不动点，不依赖组的执行顺序），得到「装完应该长什么样」；同时回传在模板里对不上的锚点，供报错时说清楚 |
| `patch-fish-soul.mjs` · `patchWechatPane()` | 判定改成三档：①与模板逐字一致 → `ALREADY`；②与「模板 + 后续锚点重放结果」一致 → `ALREADY`（新增）；③都对不上 → `--check` 下 `drifted += 1` 并按 `DRIFT` 报出（原来的盲点）。非 `--check` 重写前先备份原件，写入内容优先用重放结果，避免把别的组已打进去的改动擦掉；重放有对不上的锚点时才退回纯模板，交给后续组按 `new` 认领 |
| `README.md` | `--check` 汇总示例的「已打过」由 256 改为实测的 257；补一段「整文件投放的组怎么判」，说明漂移 0 已覆盖整文件模块 |
| `tools/gen-patch-docs.mjs` | 生成 P8 段时多写一行判定口径说明（只对 P8 生效，其余整文件组不套用这句话）；`docs/patches.md` 随之重生成 |
| `reports/upstream-compatibility.md` | 删掉头部 AI 生成声明元数据块（原 1–11 行）与尾部一行 AI 生成说明 |
| `README.md` / `CHANGELOG.md` / `docs/patches.md` | 同样清掉头尾 AI 生成声明（此前手工清理未提交，本次一并确认） |

**验证**（实测，非推断）：
- `node --check`：`patch-fish-soul.mjs` / `patch-whalegirl.mjs` / `tools/gen-patch-docs.mjs` / `audit-upstream.mjs` 全 rc=0。
- `node patch-fish-soul.mjs --check` → `改了 0 处，已打过 257 处，上游已实现 / 自动退役 2 段，漂移 0 处，失败 0 处`；P8 那行现在打的是「与重放结果一致（模板 + 后续 2 处锚点），跳过」。当前安装状态（模板 + P26 叠加）没有被误报成漂移。
- 反向验证（拷副本到临时目录，`--only wechat-pane`）：把 `lib/client.wechat.js` 改一个字符 → `漂移 1 处`；把该文件移走 → 同样 `漂移 1 处`。证明这一支现在真的会计数。
- `node patch-whalegirl.mjs --check` → W1–W22 全部跳过、W19 已存在 37 处，漂移 0、失败 0。
- `node tools/gen-patch-docs.mjs --check` → `docs/patches.md` 与 JSON 一致（233 处锚点）。
- 全仓 `git grep` 扫 AI 生成声明相关字样（元数据块键名、生成说明、`Label` / `Reserved Code` / `Producer ID` / `Propagator ID` 等）→ 无残留（跟踪文件 91 个）。
- `node audit-upstream.mjs --out <临时文件>` 重生成，与清理后的 `reports/upstream-compatibility.md` 逐行比对：只差首行「核查时间」（生成器按当天写）。

**状态**：改动仍未 git 提交（只改工作区）。

## 未编号（仓库整理，2026-11-23）：补 LICENSE、脚本去硬编码、旧笔记并入本文件

**背景**：仓库要给外人看/可能对外分发，但 `package.json` 声明 MIT 却没有 `LICENSE`，脚本里散着 `C:\Users\<用户名>\...` 这类本机绝对路径，`docs/` 下还留着两份 11-14 的手写笔记，跟现在的文档风格不搭。

**改动**：
- 新增根目录 `LICENSE`：标准 MIT 全文，版权行 `Copyright (c) 2026 Moyxi-Team`；`package.json` 的 `license` 字段本来就是 `MIT`，两者一致，未改。README 里「没有 LICENSE 文件」的说法改为指向 `LICENSE` 并标注 MIT。
- `services/` 全部脚本与 `boot-hooks/boot-hooks.mjs` 的 DSH 根目录改成「环境变量优先，未设置回退」：`.ps1` 用 `$env:DSH_ROOT` → `$env:USERPROFILE\.dsh`；`.vbs` 用 `ExpandEnvironmentStrings("%DSH_ROOT%")` → `%USERPROFILE%\.dsh`；`boot-hooks.mjs` 用 `process.env.DSH_ROOT || path.join(os.homedir(), '.dsh')`。组件安装位置同样改成环境变量（`WECHATAGENT_ROOT` / `WHALEGIRL_ROOT` / `SNOWLUMA_ROOT` / `NODE_EXE`），默认值回退到用户目录下同名文件夹。`install-boot-hook.ps1` 的 `link:` specifier 改为按 `$root` 现算，不再是固定盘符。
- `services/README.md` 第六节重写为「环境变量表 + 怎么设」，安装段落统一用 `$dsh` 变量；第八节的 MD5 对照补了一句：脚本改动后仓库版本与本机旧副本不再逐字节一致，重新覆盖复制一次即可。
- `docs/` 下两份 11-14 的手写笔记（anti-template 与 voice-tone，各含 .md 与 .diff）删除。删前把两块核心内容并进本文件：P12 anti-template 补成完整条目（4 条根因、5 处锚点改动表、正则自测、验证、生效条件），voice-tone 条目由「详见 docs/...」改成内联的逐文件改动表 + 效果边界 + 生效条件。旧笔记无其它独有信息，删除后无内容损失。

**已知未改**（需要重打补丁才能落地，不在本次范围）：
- `assets/*-hunks.json` 的部分补丁载荷里仍嵌着日志/缓存目录常量（`~/.dsh/logs`、`~/.dsh/storages/session_projcache`、`WhaleLauncher` 的 `AppData` 缓存位置）。它们会被补丁脚本写进插件源码，改动等于改运行中的代码，须同步重打对应补丁组并重启 DSH。
- `assets/wechat-services.js` 的 `WG_ROOT` 与 `patch-whalegirl.mjs` 的鲸鱼目录候选里保留了个别本机盘符路径作为兜底（`FISH_SOUL_WHALEGIRL_ROOT` / `--root` / `WHALEGIRL_ROOT` 优先）。去掉后未设该变量的机器会直接报「没找到 WhaleLauncher 安装目录」。

**验证**：`node --check` 全过（`boot-hooks.mjs` / `patch-fish-soul.mjs` / `patch-whalegirl.mjs` / `tools/gen-patch-docs.mjs` / `audit-upstream.mjs`）；`services/` 下全部 `.ps1` 过 PowerShell Parser（0 错误）；`node tools/gen-patch-docs.mjs --check` 一致；README / docs / reports 内链逐条核对，无死链。

**状态**：改动仍未 git 提交。

## 未编号（P5 dm 内升级，2026-11-17）：主动私信按类型找片「搜到即认类型」，整片不准

**症状**：抖音主动私信挑了「萝莉 / 甜妹 / 二次元」，发出去的卡片文案里根本没有这几个词；或者「萝莉」这种词压根搜不出东西（词表里没有）。

**根因**：
1. `douyin-proactive.js` 的 `searchPool()` 一个类型只搜一个词，回来直接 `srcType = 搜索词`（旧标记 `[FS-SHARE-SEARCH-TRUST]`）——**搜到即认定类型**，文案和 tags 完全不校验。
2. 类型词表是一词一类的扁平表，萝莉 / 甜妹 / 二次元这种「同义词很多」的类型召回面极窄。
3. 数据源只有浏览器搜索页：卡片常常只有半句文案、`durS` 拿不到，选片只能靠残缺字段。

**新增**（P5 dm 组内 3 处锚点内容升级 + 整文件模块同步，`--only dm` 即可）：
- `assets/douyin-proactive.js`（整文件）：
  - `[FS-SHARE-TYPE-CLUSTER]` 类型词表改成**同义词簇**（18 类，萝莉/甜妹/二次元各有自己的簇），`clusterizeOf()` 拆簇、`normalizeShareTypes()` 归一同时带 clusters。
  - `[FS-SHARE-TYPE-SCORE]` 新增打分：`scoreTypeMatch()` 按「命中簇数 × 45 + 强信号（tag/话题/标题权重）」给 0–100 分；`resolveMatchPolicy()` 三档阈值 **宽松 30 分 1 簇 / 标准 55 分 1 簇 / 严格 75 分 2 簇**，`dm.typeMatchMinScore` 可单独改分数线（留 0 = 按档位默认）；`bestTypeMatch()` + `pickShareVideo()` 低于阈值直接丢弃。
  - `searchPool()` 改成**一个类型多个词分别召回**（每词 15 条），候选按命中簇数打分排序；`[FS-SHARE-API-SOURCE]` 接口优先（`/aweme/v1/web/general/search/single/`，**显式不传 a_bogus**，实测不 403 且字段齐全），接口不通才退回浏览器搜索页，`durS` 缺失时用详情接口回填。
- `assets/dm-hunks.json` / 运行目录 `lib/config-platforms.js`：dm schema 加 `typeMatchLevel`（'' | loose | standard | strict）与 `typeMatchMinScore`（union number/string，默认 0）。
- `assets/dm-hunks.json` / 运行目录 `lib/routes-douyin.js`：设置页回显与保存透传这两项（保存时只认三档，分数线 clamp 0–100）。

**验证**：三文件 `node --check` 通过；整文件资产与运行目录 sha256 一致；hunk 三态模拟 fresh → 4 处 patched、oldver → 4 处 upgraded、newver → 4 处 skipped（幂等）；schema 穿透 6 组（空 / strict / loose+40 / BOGUS / "80" / ''）全部按预期生效且不报错；打分单测 5 例（含「今天萝莉一下」45 分被标准档丢弃）；实机接口召回「萝莉」27 条，24 条带 `durS`，标准档留 13 条、严格档留 2 条；`node tools/gen-patch-docs.mjs --check` 135 处一致。

**状态**：代码已打、补丁仓与运行目录已同步；补丁仓改动仍未 git 提交。

## 未编号（P18 proactive-norepeat，2026-11-16）：主动发言连着复读同一句

**症状**：QQ 上希希自己主动开口，隔十几分钟就发一条一模一样的话。`chat-archive.db` 里 `private:412205303` 在 11-15 一天内把「这会儿有点饿，想煮个面吃」发了 11 遍，句子一字不差。

**根因（三处叠加，都在插件本体，pnpm 重装即丢）**：
1. `lib/gateway.js` 的 `dropRepeats()` 只用 2 分钟窗口比对「刚发过的」、且规整化后 **<12 字的短句直接豁免** —— 十几分钟一轮的自发连发完全漏网（`behavior.js` 的 `findRepeatedParagraphs` 默认 `windowMs=120000 / minLen=12`），记录上限 50 条也存不住 6 小时的量。
2. `lib/life.js` 的 `idleProactive()` 用固定的理由「好久没说话了，随便聊聊」，且**只看虚拟钟间隔**（`PROACTIVE_MIN_GAP_VIRTUAL_MS=60min`）。自走层虚拟钟加速时，1 小时虚拟间隔折算成真实时间只有几分钟，同一情形同一句话就能连发十几次。
3. `lib/gateway.js` 的 `triggerProactive()` 只把固定 `reason` 塞给模型（提示词里已有「不许把理由原句搬过来」，但理由不变时模型照样照着同一情形编同一句），**没有给它看自己刚说过什么**。

**新增**：`patch-fish-soul.mjs` 第六组 `P18 proactive-norepeat`（`assets/proactive-norepeat-hunks.json`，8 处锚点，`--only proactive-norepeat` 可单跑）：
- **A 跨条复读守卫**：新增常量 `REPEAT_GUARD_WINDOW_MS=6h` / `REPEAT_GUARD_MIN_LEN=1` / `REPEAT_GUARD_KEEP=400`，`dropRepeats()` 与 `noteSent()` 改用之 —— 窗口 2 分钟 → 6 小时，取消 12 字以下豁免，记录留 400 条。有对方新消息时 `onEvent` 仍会清掉该频道记录，所以「用户再问一遍、她再答一遍」不会被误杀。
- **B 真实间隔**：`life.js` 新增 `DEFAULT_IDLE_MIN_REAL_GAP_HOURS=3`，`idleProactive()` 里按**真实时间**判定「距自己上次主动开口不足 3 小时就不发」（可用 `idleMinRealGapHours` 覆盖），虚拟钟加速不再放大频次；跳过时打一行 `这轮空闲兜底跳过`。
- **C 理由扰动 + 别撞车**：`life.js` 新增 `idleProactiveReason()`，按真实钟点 + 8 个随机切入角度生成理由（不再固定一句）；`gateway.js` 的 `triggerProactive()` 取出该频道最近 3 条自己说过的话，拼成 `avoidLine` 追加到提示词末尾，要求换话题、换说法。

**验证（本机实测）**：
- 覆盖演练：先把两个文件按 hunk 反向还原成上游原文 → `node patch-fish-soul.mjs --only proactive-norepeat --check` 输出 **8 处 PATCHED / 0 漂移**；实跑 → 8 处全打 + 冒烟 `插件入口 import 通过`；再 `--check` → **8 处 ALREADY**（幂等）。
- 产物核对：脚本打出来的 `lib/gateway.js` / `lib/life.js` 与此前手改版本逐字节一致；`node --check` 两文件均通过。
- 运行效果要重启 DSH（或重载插件）后才生效。

**状态**：代码已打、补丁已固化、幂等已验证；补丁仓改动仍未 git 提交（按惯例等确认后统一提交）。

## 未编号（W6 outbound-image，2026-11-16）：微信图片 / 表情一条也发不出去

**症状**：微信里希希发文字正常，一发图片或表情就失败，桥日志 `outbound_failed` / `text_failed`。

**根因**：`bridge/outbound_api.py` 的图片分支调用 `send_outbound_image()`，而鲸鱼运行时根本没有这个函数（鲸鱼更新把图片出站入口整块换掉了）→ `AttributeError`，图片与表情全挂。

**新增**：`patch-whalegirl.mjs` 第六组 `W6 outbound-image`——新增 `bridge/outbound_image.py`（标记 `WHALE-OUTBOUND-IMAGE`）：补齐鲸鱼运行时缺失的图片 / 表情出站实现，走与文字同款的发送通道；`bridge/app.py` 里挂 `attach` 让 `outbound_api` 能调到它，并把图片确认超时提到 25s（`WHALE-IMAGE-CONFIRM`）。`--only image` 可单跑。

**验证（本机实测）**：`node patch-whalegirl.mjs --check` **六组全 ALREADY**；模拟鲸鱼整文件覆盖后重跑自动重建，微信端真实收到图片与表情。

**状态**：本机已验证通过；补丁仓改动仍未 git 提交（按惯例等确认后统一提交）。

# 变更说明（补丁仓，非插件本体）

## 未编号（W4 voice-local + P17 微信服务面板，2026-11-16）：微信语音全挂、DSH 重启后鲸鱼侧不会自己回来

**症状**：微信里希希只发文字，语音一条都出不来；桥日志 `自动语音接口：HTTP=None 首响应=None 总耗时=0ms` → `自动语音：failed 参数错误。`，之后连报错也被吞成 `record:failed`。

**根因（同一文件里两处，都是鲸鱼更新整份替换掉的）**：
1. `bridge/voice_mixin.py` 的 `send_voice_reply` 缺 `audio=None` 形参，而 `bridge/outbound_api.py` 的 `record` 分支固定传 `audio=`，直接 `TypeError` → 失败列表只有 `record:TypeError`。
2. 补上形参后仍走到 exe 的语音发送，而本机 exe 4.1.2 打不开播放设备、恒报「参数错误。」；V-1b 的「桥内本地录音」分支同样被更新冲掉了，于是没有任何兜底路径。

**新增**：`patch-whalegirl.mjs` 第四组 `W4 voice-local`——恢复 `audio` 形参，并在 `voice_reply.deliver(...)` 之前插入本地录音分支（`voice_local.enabled()` 为真时：有 dsh 送来的 mp3 就用，没有就用 `voice_local.synthesize()` 现合成 → `voice_local.deliver()` 转 WAV、热键录音、发送；本地路径失败才回退 exe）。标记 `WHALE-VOICE-LOCAL`，`--only voicelocal` 可单跑。

**验证（本机实测）**：
- `node patch-whalegirl.mjs --check` → W1/W2/W3/W4 四组全 `ALREADY`。
- 重启 python 桥后 `POST 8899/outbound`（`kind=record`，只给 text 不给音频）→ `{"ok":true,"sent":1}`，桥日志 `V-1b 兜底合成完成 32952 字节` → `V-1b 已转 WAV` → 发送成功，微信真实收到语音。
- 注意：`prepare` 用会话名精确匹配开会话，`chatName` 必须与微信侧备注一致（含零宽字符），传 `wxid` 或去掉零宽的裸名会得到 `record:local:no-chat`。

**同时**：插件侧 `P17 wechat-services`（`lib/wechat-services.js` + `lib/routes.js` 的 `/channels/wechat-services`）给微信设置页加了「服务状态 + 一键拉起」：8787 / 8899 / 11233 三个端口探活、最后收到微信消息的时间、按「鲸鱼启动器 → server.js → python 桥」顺序补缺拉起。DSH 重启后面板才会加载新代码。

**状态**：语音链路与面板均已本机验证通过。补丁仓改动仍未 git 提交（按惯例等确认后统一提交）。
## 未编号（W3 probe-clean + 微信群放行 P16，2026-11-16）：入站通了、出站被探测草稿堵死

**症状**：群里 @希希 有反应（dsh 侧 07:34:05 已生成「在呢」并写进 `chat-archive.db`），但微信里一个字都没出来；桥日志停在 `input_not_empty`。

**根因（两处，先后叠加）**：
1. dsh 侧闸门：`wechat.groupAllowList` 存的是纯数字群号，入站 `targetId` 带 `@chatroom` 后缀，`includes` 永远不命中 → 群消息被静默丢弃（P16 `wechat-groupmatch`，`gateway.js` 改 1 处、0 漂移）。
2. 鲸鱼侧出站：`bridge/bg_sender.py` 的 `send()` 在输入框非空时**只记日志就 `return input_not_empty`**，而框里的「鲸」是 `detect_char_mode` 探测留下的残留（`_PROBE_TEXTS`）。注释写着「删掉后再发」，代码并没有删 —— 于是这个群永久发不出去。

**新增**：`patch-whalegirl.mjs` 第三组 `W3 probe-clean`——识别为探测残留时先 `_clear_composer(hwnd, edit)` 清空，复查为空就继续发，清不掉才 `return input_dirty`；用户真实草稿（非 `_PROBE_TEXTS`）仍按原逻辑 `input_not_empty` 拒发。整组替换式（`replaceOnce`），标记 `WHALE-PROBE-CLEAN`。

**验证（本机实测）**：
- 覆盖演练：未打补丁的官方 `bg_sender.py` 放进临时 root → `node patch-whalegirl.mjs --root …` 输出 `PATCHED 1`，补后 `py_compile` 通过；再跑一次 → `ALREADY`（幂等）。
- 真机：重启 python 桥后注入群消息，桥日志 `核对 目标 → 通过` → `已清掉编码探测残留的「鲸」，继续发送（不是用户草稿）` → `编码实测 → utf16` → `后台通道发送成功（sent，4.5s）`；dsh 侧同时产出回复，微信端真实投递。
- 端口 8787 / 8899 / 11233 全在听；`node patch-whalegirl.mjs --check` 三组均 `ALREADY`。

**状态**：本机已修到「微信群里希希能说话、dsh 回复能发出去」。补丁仓改动仍未 git 提交（按惯例等确认后统一提交）。


本文件记录本仓库每次打给 `dsh-fish-soul`（已安装那一份）的补丁改动：改了什么、开关在哪、配额怎么算、怎么验证、怎么回滚。
不含上游源码，也不改上游版本号。

---

## 未编号（鲸鱼桥 W1/W2 固化 + 看门狗自动重放，2026-11-16）：微信被鲸鱼更新冲回鲸鲸人格

**症状**：微信群里希希不说话，回话的是鲸鲸自己的口气；`8899` 也不再监听，dsh 侧回复发不出去。

**根因**：鲸鱼 App 2026-11-15 22:09 的更新把 `src/http/routes/bridge.js` 与 `bridge/app.py` 整文件换回官方版，两段本地补丁一起消失——
- `bridge.js` 的 `[WHALE-DSH-FORWARD]` 段（入站 POST 到 dsh `11233/fish-soul/wechat/inbound` 后返回 `action='none'`）没了，桥退回自己回话；
- `app.py` 的 `BridgeRuntime.start()` 里 `outbound_api` 的 `bind + start` 调用没了（`[WHALE-DSH-OUTBOUND]`），`127.0.0.1:8899/outbound` 不监听。
`data/dsh-forward.json` 本身完好（`enabled=true`、url 指向 11233），所以不是开关问题。

**新增**：
- `patch-whalegirl.mjs`——鲸鱼侧独立补丁入口，W1 `bridge-forward` / W2 `app-outbound` 两组，按 `WHALE-DSH-FORWARD` / `WHALE-DSH-OUTBOUND` 标记判 `ALREADY` / `PATCHED` / `DRIFT`，改前备份到 `~/.dsh/backup/whalegirl-patch-<时间戳>/`，`--check` 只判定不写盘。
- `package.json`：`patch` / `check` 改成先跑 `patch-fish-soul.mjs` 再跑 `patch-whalegirl.mjs`；另加 `patch:whalegirl` / `check:whalegirl`。
- `services/fish-stack-watchdog.ps1`：主循环加 whalegirl patch guard，每 10 分钟静默重放一次（幂等），补上只写日志 `whalegirl patch replayed, restart WhaleLauncher to take effect`，**不擅自重启鲸鱼**；state 加 `lastWhalegirlPatch` 键。

**验证（本机实测）**：
- `node patch-whalegirl.mjs --check` → 两组均在位；`node --check bridge.js`、`py_compile app.py` 均通过；输出与手写验证版逐字节一致（bridge.js 7616 字符 / app.py 19086 字符）。
- **覆盖演练**：把 `bridge.js` / `app.py` 换回官方原版（标记数归零），把 state 的 `lastWhalegirlPatch` 清零，重启看门狗 26 秒后标记自动回到 5 处 / 1 处，日志出现 `whalegirl patch replayed ... PATCH_APPLIED 1`，被冲掉的文件已被脚本备份。
- 重启后端口：8787（node server.js）/ 8899（python 桥）/ 11233（dsh 入站）全在听；`GET 8899/outbound` 返 `{"ok":true,"ready":true}`；`data/bridge-ready.json` 由 python 桥在 06:36 重新写入；`POST 11233/fish-soul/wechat/inbound`（白名单外的假群）返 `{"ok":true,"accepted":1}`，即转发目的地可用且不会误发消息。

**踩坑备忘**：
- 看门狗实际运行的是 `~/.dsh/fish-stack-watchdog.ps1`，**不是**仓库里的 `services/` 副本——只改仓库等于没改，必须同步过去再重启实例（本轮踩过一次：改完 state 里迟迟没有 `lastWhalegirlPatch`，就是因为跑的还是 11-12 的旧副本）。
- PowerShell 5.1 从 node 捕获 stdout 时按 GBK 解码，中文「已补上」匹配不上，改用英文标记 `PATCH_APPLIED`。
- 捕鲸鱼更新后不会自动重启服务，补丁补上后仍需重启 8787 与 python 桥才生效。

**状态**：本机已修复并固化；补丁仓改动**仍未 git 提交**（等确认后统一提交）。


## 未编号（本机升到 0.16.6 + 幂等缺陷修复，2026-11-15）：补齐安装落地

**背景**：上游 0.16.6（2026-11-14 发布）比本机 0.15.55 高一版，需要先把 0.16.6 装上、再打补丁。

**上游 0.16.6 改了什么**（0.15.55 → 0.16.6，30 个文件，+1059 / -157）：
- 新增 `lib/voice-files.js`（语音落盘）；`config-schema.js` 多三个开关，默认全关：`mentionOnly`、`saveIncoming`、`desktopTts`。
- `gateway.js`（+329）：抖音并会话改成「先数字 uid、再昵称定位候选、绑定表确认」两级，昵称只定位不授权（堵冒充改昵称读别人私聊）；语音文件落盘、回复窗口默认 120 分钟。
- `index.js`（+93）：老表情包补标签（看图打标，`needImages:true`，模型看不到图就返回 null 而不是编标签）；补挂人格段加守卫 —— 以前 `agent/inbox/inserted` 对每个会话都无条件补挂，用户自己开的技术对话会被注入肥鱼人格（#40 的老病换了条路复发）。
- `channels/douyin.js`（+99）、`client.soul.js`（+62）、`stickers.js`（+72）、`douyin-bridge/douyin-dm.mjs`（+53）等；README 补了语音文件（#101）、本地 voice-out、周记派生记忆的说明。

**兼容性**：与「锚点重锚 0.16.6」那轮结论一致，**无需再重锚**。
- 干净 0.16.6 从零实打：`改了 143 / 已打过 6 / 退役 3 / 漂移 0 / 失败 0`，入口 import 冒烟通过。
- 上游审计：`可退役 10 / 仍需 119 / 漂移 0`。

**安装动作**：
- 备份 `~/.dsh/backup/fish-soul-0.15.55-20261115-073211`；用 0.16.6 干净包覆盖 `profiles/desktop/node_modules/dsh-fish-soul`（普通目录，数据在 `~/.dsh/fish-soul/soul.db`，不受影响）。
- `profiles/desktop/package.json` 的 `dsh-fish-soul` 声明与 `pnpm-lock.yaml`（specifier / version / integrity）同步到 0.16.6，lock 备份 `pnpm-lock.yaml.bak-fs0166-20261115-073416`。不改的话下次 `pnpm install` 会把插件按 lock 降回 0.15.55。

**同时修的补丁仓缺陷（重要）**：`wechat-transport-gateway-08`（onWechatMessage + wechatToMessage）**不幂等**。
- 根因：它的 `marker` 是插入整段（2626 字符）里含 `masterTakeover` 判断的旧版文本，而兄弟补丁 `wechat-master-04` 打完会改写这段 —— 于是 `text.includes(NEW)` 和 `text.includes(MARK)` 双双落空，判定「这条还没打」，`OLD`（一行 QQ 注释锚点）又一直在 → **每实跑一次就再插一整段**。插进来的副本是「未打 master 补丁」的旧方法体，同名方法后者覆盖前者，等于把主人私聊接管开关悄悄回退。
- 修法：只动 `assets/wechat-transport-hunks.json` 里这条的 `marker`，从整段缩成不会被兄弟补丁改动的一行注释（`* 微信入站（来自 wechat-inbound.js，由 WechatAgent 的 social-bridge 转发）。[FS-WECHAT-TRANSPORT]`），判定即可命中。
- 验证：干净包首跑仍是 `143 / 6 / 3 / 0 / 0`；紧接着 `--check` → `改了 0 / 已打过 149 / 漂移 0`（修复前是 `改了 1`）；本机已装那份 `--check` → `改了 0 / 已打过 149 / 漂移 0`。

**踩坑备忘**：`patch-fish-soul.mjs` 对**已打过补丁的目录**再实跑，不保证幂等 —— 只有 `--check` 是安全的。升级/重打一律走「干净包解包 → 打一次」。marker 若抄了会被兄弟补丁改写的代码，就会退化成"永远重打"。

**状态**：本机已跑 0.16.6，需重启 DeepSeek Harness 才生效。补丁仓改动（含本轮 marker 与 CHANGELOG）**仍未 git 提交**。

---

## 未编号（锚点重锚 0.16.6，2026-11-15）：13 处审计漂移

**症状**：`node audit-upstream.mjs`（0.16.6）报 13 处 DRIFT —— W22、wechat-master-01~04/07~11、gw-dm-session-send、douyin-music-trace、index-remount-our-session。

**根因**（三类，别混为一谈）：
1. **真·上游改版**（4 处，锚点内容变了）：`W22` 上游在 `channel` 与 `ownerOfName` 之间插了 `const inTurn = new Set(ownerIds);`；`gw-dm-session-send` 上游 `journalOut` 多传了 `{ ownerId }`；`douyin-music-trace` 上游 `chooseMusic` 已改成返回 `{ song, duplicate }` 对象；`W35` 不是上游改的，是我们自己 `W34`（插 animPrefs）先落盘把 `W35` 的 5 行 old 打断了 —— 顺序依赖，锚点必须缩到只覆盖签名行。
2. **兄弟补丁写入的锚点**（9 处 wechat-master-01~04/07~11）：`masterUserIds` / `masterTakeover` / `douyinOutbound` 这些标识符上游从来没有，是 `W27`、`wechat-transport-*`、`W43`、`W45` 打进去的。补丁组按序号跑，打得到；**审计脚本只看干净上游，当然找不到** → 这类噪音用 `dependsOn` 标注即可，不算漂移。
3. **上游已自己修好**（1 处）：`index-remount-our-session`（自家会话补挂人格段）。0.16.6 的 `index.js` 已自带 `mountSectionsFor(payload?.agent)` 调用，补丁退役。

**改了什么**：只动 `assets/*-hunks.json`，一行插件代码没碰。
- `wechat-hunks.json` W22：old/new 补上 `inTurn` 行（old 6 行、new 12 行），`isWechat` 认前缀逻辑不变。
- `dm-hunks.json` gw-dm-session-send：old/new 的 `journalOut` 调用补 `{ ownerId: st.journalOwnerId ?? null }`，`marker` 保持 `st.douyinSent = ok && delivered === true`。
- `douyin-hunks.json` douyin-music-trace：按 0.16.6 新结构重写（`{ song, duplicate }` 返回、`counts` 去重计数），并在给模型前用 `junk` 正则滤掉「创作的原声 / 自带流量 / 纯音乐 / 伴奏 / BGM」，滤完为空才退回全量；挑中时留一条 `note('post', …配了首《X》)` 便于回溯。
- `wechat-pane-hunks.json` W35：old/new 从 5 行收到**只覆盖签名行**，`marker` 同步换成新签名 —— 这样 `W34` 先插入 `animPrefs` 也不会再打断它（`animPrefs` 里的 `typeof animatedFirst` 守护继续留着做双保险）。
- `index-hunks.json` index-remount-our-session：`upstreamFixed = {"present":"mountSectionsFor(payload?.agent);"}` + `dependsOn=["index-remount-map"]`，两端（干净上游 / 本机已改版）都判退役，不再刷告警。
- `wechat-master-hunks.json`：01/02 → `W27`，03 → `wechat-transport-gateway-06`，04 → `wechat-transport-gateway-08`，07~10 → `W43`，11 → `W45`。

**怎么验**（三条都过）：
- 干净 0.16.6 全量重打（`--root <全新解包目录> --json`）：`改了 143 处、已打过 6、退役 3、漂移 0、失败 0`，P0 冒烟 import 通过。
- 上游审计：`可退役 10 / 仍需 119 / 漂移 0`（可退役 = 原 9 处 share-* + index-remount-our-session）。
- 本机已装那份（0.15.x 已打 149 处）：`--check` → `改了 0、已打过 149、漂移 0`，不会误重打、也不会误升。

**状态**：补丁仓已固化，**尚未 git 提交**。本机 lib 不用动（这轮只是让补丁能对上 0.16.6），等真升级时直接跑 `patch-fish-soul.mjs` 即可。

**踩坑备忘**：`dependsOn` 只能消 `audit` 的噪音，`patch` 的 DRIFT 判定不看它 —— 要让一份 hunk 在"新旧两代源码"上都不报警，只能靠 `upstreamFixed.present` 挑一句两代都有的代码，或用 `upgradeOld`；`upgradeOld` 只在"旧 new → 新 new"是等量替换时可用，别拿它做删行。

## 未编号（meme parity，2026-11-15）：表情包两端发的不是同一张

**症状**：同一句回复，DSH 会话窗里显示的表情图和 QQ / 微信 / 抖音实际发出去的不是同一张。

**根因**：会话端用 dsh-meme 前端匹配（caption 精确 → 关键词 → 分词），出站另写一套（情绪桶 + 词面打分 + 随机打散 + 本地收藏优先），两端不同源。

**改了什么**：`assets/meme-bridge.js` 逐字移植前端 7 个函数（`foldCaption` / `looseCaption` / `splitDescTokens` / `addIndexKey` / `buildMemeIndex` / `buildMemeSearch` / `matchDesc`）并新增 `pickByFrontendDesc`，`pick()` 先走 parity、命中即返回 `viaFrontend:true`；`stickers.js` 新增 `pickMemeParity` 并透传 `animated`；微信只认 GIF 时（wantAnim）跳过 parity 的静态图改走 GIF 通道，strict 拿不到 GIF 就不发。
唯一允许的两端差异：索引里存的值不同——前端 `toUrl(row)`（浏览器 url），出站 `row.abs`（本地绝对路径），匹配算法本身一致。

**怎么验**：`node tools/verify-meme-parity.mjs`（两端匹配算法归一化后逐字符一致，分叉即退出码 1）；`node tools/verify-meme-wechat.mjs`（QQ 发前端同款静态图 / 微信换真 GIF / strict 只认 GIF，当前 5/5 过）。

**状态**：lib 已生效（需重启 DSH 加载），补丁已固化（全量 149 处、漂移 0）。动图通道返回的是 `<ws>/_stickers/` 下的文件名而不是绝对路径，写测试脚本时别直接 `existsSync(file)`。

## 未编号（P12 anti-template，2026-11-14）：主动说话别再「刚看到个」起头

**为什么上一轮之后还有**：voice-tone 那轮只改了开口措辞与基线，没覆盖「主动说话」这条链路，根因四处：
① `lib/gateway.js` 主动开口提示词只列了「刚刷到 / 刷到个 / 看到个」，漏了「刚看到个 / 刚看到一个」；
② `lib/life.js` 分享由头写成「素材（不是让你复述这段…）」「你要把这个链接发给对方」，指令感太强，模型顺手用「刚看到个」交代来源；
③ `lib/social.js` 的 `bannedOpening` 正则只认「刷到 / 看到一个 / 发现」，「刚看到个 / 看了个 / 瞅见 / 听说」全部漏检，犯规也没有兜底改写；
④ `lib/behavior.js` 只有「别用括号写神态」「别客套」，没有一条明确禁止交代消息来源。

**改了什么**（`P12 anti-template`，`assets/anti-template-hunks.json` 5 处锚点；重放 `node patch-fish-soul.mjs --only anti-template`）：

| 目标 | 位置 | 改动 |
| --- | --- | --- |
| `lib/behavior.js` | 人格提示词（`[说话方式]` 之后） | 新增 `[别交代来源]`：不许用「刚看到 / 刚刷到 / 刚发现 / 刚听说 / 今天看到 / 最近刷到」起头讲看到的事，也不许交代消息从哪儿来 |
| `lib/gateway.js` | 主动开口提示词（QQ / 微信 / B站 / 桌面） | 「别用…这类开头」换成开头三条死规矩：首句不许「刚/刚刚/刚才/今天/最近」+ 看到/刷到/发现/听说 打头；不许交代怎么知道的；不许把由头原句搬过来；并加正向示范（落到具体场景） |
| `lib/gateway.js` | 抖音私信分享跟话 | 起手禁词扩到「刚看到 / 刚刷到 / 刷到个 / 看到一个 / 发了条 / 给你看个 / 分享个」，并明令别解释从哪儿翻出来的 |
| `lib/life.js` | 分享由头 `reason` 模板 | 「素材 / 链接」改成中性描述，加「别用刚看到/刷到/看到/听说这类起头，直接从里面的细节说起」，顺手修掉混进提示词的多余引号 |
| `lib/social.js` | `bannedOpening` 正则 | 扩到 `刚／刚刚／刚才／今天／最近 + 看到｜看见｜刷到｜发现｜听说｜瞅见｜瞄到` 与 `看了个｜看了段｜看到个｜看到段`；`openingClash` 兜底改写同步生效 |

**正则自测**（`bannedOpening` 判主动开口首句）：

```text
BLOCK  刚看到个视频，笑死我了     BLOCK  刚看到一个挺离谱的
BLOCK  看到你就想笑              BLOCK  刷到个猫
BLOCK  我刚瞅见隔壁搬东西        BLOCK  听说他们要涨价了
pass   楼下那家店关门了          pass   洗到一半没水了
pass   今天下班早                pass   想吃冰的
```

**怎么验**：`node --check` 四个文件全部通过；锚点补丁在「备份原件」上重放，结果与运行库逐字节一致（behavior / gateway / life / social 四文件）；`node patch-fish-soul.mjs --check --only anti-template` → 已打过 5 处、漂移 0、失败 0。

**生效**：改的是 `node_modules/dsh-fish-soul/lib/`，重启 DSH 才生效；上游升级 / 重装整包覆盖后重跑 `node patch-fish-soul.mjs` 即可重放（`tools/verify-install.mjs` 可体检版本一致性）。

---

## 未编号（voice-tone，2026-11-14）：希希一开口就是「刚刷到个 xxx」

**症状**：QQ 私聊主动开口、B站/抖音动态、抖音私信分享语，反复用「刚刷到个…」起手，模板腔。

**根因**：不是人格卡的事，是提示词把**成品壳**递给了模型——素材行写死「你刚在 B站刷到一个视频：」「你刚在抖音刷到一个视频：」，
分享由头写死「你刚在 X 刷到一个视频《…》，你看完觉得：…」；她照壳填空，于是每条都从"刷到"起。另外 `memory` / `social_post`
里存下的印象也带这层壳，回流进动态题材时再次强化。

**改了什么**：6 个文件 8 处，逐文件明细见下表。
要点：① 素材行改为中性「素材（信息流里的一条，你正在往下划）：」；② 由头改为「你当时的反应」，并明示禁用「刷到/看到/刚发现/给你分享」起手；
③ `social.js` 取出记忆时剥掉「我在 X 刷到《…》：」外壳；④ 新增 `bannedOpening()` 套话开头判定，动态侧命中即重写一次（硬校验）；
⑤ gateway 两处主动开口触发文案加禁用起手；⑥ `assets/douyin-proactive.js` 基线同步。

逐文件：

| 文件 | 位置 | 改动 |
| --- | --- | --- |
| `lib/browse.js` | `promptFor()` | 素材首行「你刚在 B站刷到一个视频：」→「素材（B站信息流里的一条，你正在往下划）：」；感受要求下新增反套话起手约束 |
| `lib/douyin-browse.js` | `promptFor()` | 同上（抖音版） |
| `lib/life.js` | `queueShare()` | 分享由头不再写「你刚在 X 刷到一个视频《…》，你看完觉得：…」，改为「素材…你当时的反应…」，明确禁用「刷到/看到/刚发现/给你分享」起手、禁止复述标题 |
| `lib/life.js` | `runDream()` | `missedPending.reason` 要求写成具体话点，禁止「刷到个视频给他看」这类空壳 |
| `lib/social.js` | `postPrompt()` | `mine` / `watched` 取出后剥掉「我在 X 刷到《…》：」这层壳，只留当时的印象；保留开头禁词表与「最近开头」展示 |
| `lib/social.js` | `bannedOpening()` 新增 + `post()` | 新增套话开头判定（刚刷到 / 刷到个 / 刷到一个 / 看到一个 / 刚刷完…，允许前缀「我 / 刚才 / 今天 / 最近」）；命中与「撞最近开头」合并为一次重写，各只重写一次，避免吞动态 |
| `lib/gateway.js` | `triggerProactive()` | 触发文案 `理由：` → `由头（仅供你想说什么，不要复述）：`，并加入「别用刚刷到 / 看到个 / 给你分享这类开头、别交代你怎么知道的、别搬由头原句」 |
| `lib/gateway.js` | `triggerDouyinProactive()` | 抖音私信跟卡片那句加禁用起手，并把「就着这条视频本身说」落到「从被戳到的那一点说起」 |
| `assets/douyin-proactive.js` | `draft()` | 基线已同步：视频说明不再出现「把刚刷到的一个视频单独发过去」，改为「这句话旁边会配一条视频」；新增禁用起手 |
| `lib/index.js` | 聊天上下文注入块 | 标签「[你最近在 B站/抖音刷到的…]」→「看过的」，括号里补「别提你是怎么知道的」（标签本身也会被模型模仿成句型） |

**效果边界**：动态侧有硬校验——`bannedOpening()` 命中即重写，第二次仍命中才放行，动态基本不会再以「刚刷到」开头；主动开口 / 分享语由会话模型写，属提示词级约束（无硬校验），靠「不再给成品壳 + 明示禁用起手」压低复发率，若仍复发，下一步在出站前加同款 `bannedOpening` 拦截重写。

**生效条件**：改的是 `node_modules/dsh-fish-soul/lib/*`，需要重启 DSH（或插件重载）才生效。

**状态**：lib 改动已生效于本机（需重启 DSH 加载）。**尚未**固化为 `*-hunks.json` 锚点补丁，上游升级重装会覆盖 lib，届时按 docs 重放。

---

## P10 追加：微信表情还是发静态图 —— 漏的是 `meme-cache` 那条路（不是挑图策略坏了）

**为什么还发静态**：P10 第一版把「换动图」的条件写成"路径在 `_stickers` 里"。可借 dsh-meme 挑图时，
命中的图会先被复制到 `meme-cache\meme-<sha1>.webp` 再出站——那条路径不在 `_stickers` 里，于是
换图整个被跳过，微信收到一张 webp，渲染成不动的一张。日志里 13:37 那条 `sticker …meme-72e90d42b9b5.webp
fromMeme=true` 就是这么来的。挑图策略本身没坏（实测见下）。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/wechat-master-hunks.json` → `wechat-master-05`（gateway.js） | 换图判定从"只认 `_stickers`"改成**所有静态图**（`.png/.jpg/.jpeg/.webp/.bmp`，含 `meme-cache` 里的缓存副本）；带 `upgradeOld`，已打过旧版的机器直接升到新版，不会两段并存 |
| `assets/wechat-master-hunks.json` → `wechat-master-06`（gateway-media.js） | `wechatAnimatedSwap()` 三处收紧：① 严格开关 `animatedStrict` **真的透传**给 `meme.pick`（以前写死 `false`，开了严格也没用）；② 缓存文件名是 sha1（`meme-72e90d42b9b5`），拿它当"感觉"等于没给词——改用**本轮挑图描述**兜底（`lastWechatSticker.desc`，没有就 `日常`）；③ 换不到时严格模式返回空 file（这张不发），非严格原样发 |
| `assets/client.wechat.js` | `tipText()`：`ui.Row` 只把 **string** 型 `desc` 挂成悬停 tip，数组型会整段消失——`linkTip` / `lastTip` / `SOUL_SIDE` / `AGENT_SIDE` 全部先拼成多行文本再挂，说明真的只在悬停里出现 |

**实测（不改线上代码，直接 import 插件里的 meme-bridge，用真图库跑）**

```text
status = {"ok":true,"total":660,"animated":11}
gifPool size = 11
feel=得意  -> meme-678ac7165011.gif animated=true viaPool=true
feel=害羞  -> meme-0cf00b0cb73a.gif animated=true viaPool=true
feel=开心  -> meme-678ac7165011.gif animated=true viaPool=true
feel=亲亲  -> meme-ef7ac259e479.gif animated=true viaPool=true
strict     -> meme-678ac7165011.gif animated=true
默认(不过滤)-> meme-d0eb733fb113.webp animated=false
```

结论：只要 `animatedFirst` 传下去（P10 已接），图库那 11 张 GIF 就能被挑中；之所以此前还发静态，
是**出站换图在 `meme-cache` 路径上没触发**，以及旧运行时根本没把动画偏好传进 `pick`。两条这次都补上了。

**怎么验证**

```powershell
node patch-fish-soul.mjs --only wechat-master   # 05 / 06 显示「旧版已打 → 升到新版」
node patch-fish-soul.mjs --check                # 漂移 0 处、失败 0 处
```

重开 DeepSeek Harness 后，在微信私聊让她发个表情，面板「平台 → 微信 → 上一张挑的」里看
`是不是 GIF：是`，文件名为 `meme-*.gif`。

---

## 新增 P10：微信主人接管开关 + 静态表情换动图 + 面板状态；services/ 跟随启动脚本入库

**为什么改**：三件事凑一起。

1. **微信发出去的表情包是静止的**。模型挑表情时给的是 `_stickers` 里的静态 PNG/JPG（文件名、`animated` 标记都来自 dsh-meme 图库），而微信只有 GIF 才会自己动——于是「让她发个动态表情」最终发出去一定是一张不动图。挑图策略本身没坏，缺的是**出站前把静态候选换成真 GIF**这一步。
2. **面板上看不出微信这条线到底通没通**。会话是否正确落进「鱼」工作区的「微信·嘉新（主人）」、有没有认出主人 canonical、上次挑图挑到了什么，全要翻日志；也不给关的地方——想让她别接管私聊，只能改配置文件。
3. **平台 → 微信设置页太长太吵**。选项说明每项都是整段话铺在页面上，一眼看不出哪个是关键开关；同页还混着「借 dsh-meme 表情库」这类本该一眼看到开没开的东西。

顺手把**跟随 DSH 启动的那套服务脚本**也收进仓库（`services/`）。之前它们只在本机 `.dsh` 里，重装或换机就丢了，而「DSH 起来才起服务、DSH 关掉 5 分钟内退场」这个行为全靠它们。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/wechat-master-hunks.json`（新增，11 处） | `config-schema.js` 2 处：让 `wechat.masterTakeover`（默认开）与 `interject.masterQuiet` / `masterQuietMinutes` **真的存得住**（以前面板上开了、保存完就回落）；`gateway.js` 3 处：运行配置带上 `masterTakeover`、关掉后**主人私聊整条不进 soul**（不回复、不记记忆，交回 WechatAgent 自己回）、出站时把 `_stickers` 里的静态候选换成真动图；`gateway-media.js` 1 处：新增 `wechatAnimatedSwap()`，拿文件名当「感觉」去 dsh-meme 图库换一张真 GIF（`animatedStrict` 语义，挑不到就不发静态图，池里没 GIF 时按原样退回）；`routes.js` 5 处：`/state` 算出「微信·嘉新（主人）」会话状态（认没认出主人、落没落进「鱼」工作区、最后活跃时间）+ 表情体检（借库开没开、图库里有多少张 GIF、上次挑图结果），并把两项与 `masterTakeover` 一起回给面板、保存时接受该开关 |
| `assets/client.wechat.js`（整文件，20 处锚点） | 平台 → 微信页重排：**每个选项的说明收进 `title`（鼠标悬停才显示）**，页内只留「分组标题 + 开关名 + 当前值」；顶部新增**主人会话状态卡**（生效 / 未生效、落到哪个工作区、最后活跃）与**表情体检条**（借库状态 / GIF 张数 / 上次挑图），并把「借 dsh-meme 的表情库」从 QQ 页挪到本页（关掉即回到原版行为） |
| `assets/wechat-transport-hunks.json` | `gateway` 06 / 08 两处注入 `FS-WECHAT-MASTER-GATE`：开关读取 + 关掉后不进 soul 的判定（运输层与 P10 同一判据，避免两处各判一套） |
| `assets/meme-bridge.js`（整文件） | 同步为插件 `lib/` 最新版：加 `isGif` / `usable` 判定、返回值带 `animated` 标记——动图换图要按这两个字段筛 |
| `assets/wechat-pane-hunks.json` | 删掉 W39 / W41（内容已并进 `client.wechat.js` 整文件，留着只会重复插入） |
| `patch-fish-soul.mjs` | 注册 `patchWechatMaster()`（`--only wechat-master`）；新增 `sameText()` 整文件比对**忽略换行风格**——`wechat-inbound.js` / `channels/wechat.js` 当初是 CRLF 手写的，以前每次 `--check` 都被判「不一致」重写一遍 |
| `audit-upstream.mjs` / `tools/gen-patch-docs.mjs` | 两处 `GROUPS` / `rows` 补 P10（不补就等于这组没人跟上游对表、也不进逐处清单） |
| `services/`（新增，14 个文件） | 跟随 DSH 启动的服务栈整体入库：`app-triggered-boot.ps1/.vbs`（2 分钟去抖入口）、`install-boot-hook.ps1`（幂等修 `dsh-boot-hooks` 注册，DSH 更新会冲掉）、`boot-hooks/`（cordis 插件本体，住 node_modules 外）、`fish-stack-watchdog.ps1/.vbs`（17890 / 3001 / 8791）、`wechat-stack-watchdog.ps1/.vbs`（11229 + 11234 + 定时重打 bridge 接线）、`wechat-bridge-start.ps1/.vbs`、`README.md`（触发链 / 端口表 / 安装 / 验证 / 卸载 / 换机要改的硬编码路径）。**不含任何 token**：`SOCIAL_DSH_TOKEN` 是起服时从 `WechatAgent\data\workspace\state\social-dsh-token.txt` 现读的 |
| `README.md`、`docs/patches.md` | 组表补 P10、`--only` 列表补 `wechat-master`、仓库内容补 `services/` 与 P9/P10 资产；处数 112 → **121 处锚点**（`gen-patch-docs.mjs` 重生成，`--check` 一致） |

**怎么验证**（实跑结果）

```powershell
# 1) 逐处核对：本机这份插件是不是都已经打上了
node patch-fish-soul.mjs --check
# 结果：改了 0 处，已打过 135 处，上游已实现 / 自动退役 3 段，漂移 0 处，失败 0 处
#       （含「lib/client.wechat.js 已是最新，跳过」与 meme-bridge 两处 isGif / animated 判定）

# 2) 文档与 JSON 是否同步
node tools/gen-patch-docs.mjs --check
# 结果：一致（121 处锚点）

# 3) 语法
node --check audit-upstream.mjs   # ok
```

**重启之后怎么看生效**

1. 设置 → 平台 → 微信：顶部状态卡应显示**生效**、写清落在「鱼」工作区的「微信·嘉新（主人）」、带最后活跃时间；「借 dsh-meme 的表情库」显示**已开**、GIF **张数 > 0**。
2. 微信里让她发个动态表情：出站日志应出现换图（`wechatAnimatedSwap`），收到的应是会动的 GIF；若她反复发静态图，先看体检条的「GIF 张数」——为 0 说明图库里真没有动图，得先在 dsh-meme 那边补。
3. 把「主人私聊接管」关掉再发消息：微信仍由 WechatAgent 自己回，**不应**出现希希的第二条回复，也不该往记忆里写。

**回滚**：面板上把「主人私聊接管」关掉即可回到「微信不接管私聊」；要连动图换图一起去掉，`node patch-fish-soul.mjs --only wechat-master --check` 之后按需用打补丁前的自动备份（`~/.dsh/backup/fish-soul-patch-<时间戳>`）恢复 `lib/`。`services/` 与本仓库补丁互不依赖，停用见 `services/README.md` 第五节。

---

---

## 新增 P9：微信运输层入库（入站口 + 出站通道 + 网关挂载）

**为什么改**：0.15.36 的适配只恢复了「修改型」补丁，微信真正收发消息要用的运输层从来没进过仓库——`assets/` 里没有 `wechat-inbound.js`、`channels/wechat.js`，`wechat-hunks.json` 里也搜不到 `onWechatMessage` / `this.wechat` / `11233`。后果是重装或重打补丁之后，微信那侧虽然配置还在（`wechatagent.json` 的 `brain=fish-soul`、`bridge-config.json` 的 `inboundUrl=http://127.0.0.1:11233/...`），但 11233 / 11234 两个端口没人监听，微信消息直接掉回 WechatAgent 的「未分组」会话，希希不接话。这次把三件套补齐并纳入体检。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/wechat-inbound.js`（新增） | 入站口整文件：本机回环 HTTP（默认 `127.0.0.1:11233`）收 WechatAgent 侧 `social-bridge` POST 过来的微信消息，token 鉴权 → 拆事件（私聊 / 群聊 / 自己发的）→ 交给 `gateway.onWechatMessage`，之后完全复用 QQ 那条判定 / 会话 / 记忆链路 |
| `assets/channels.wechat.js`（新增） | 出站通道整文件：`WechatChannel` 实现 `ChatGateway` 要的通道接口（`connected` / `send`），把 OneBot 风格的出站段转成 HTTP 交给 bridge，由 WechatAgent 用它自己那套链路（表情选图、回执、节流）真正发出去 |
| `assets/wechat-transport-hunks.json`（新增，20 处） | `gateway.js` 14 处：构造参数收 `wechat`、`this.wechat`、`wechatConfig()` / `channelFor()` / `isMasterOf()` / `trackMasterActivity()`、Outbox 选通道与 shim、`allSessions` 带上微信会话、`chatTitle` 微信分支、`onWechatMessage` + `wechatToMessage`、`decide` 三处（主人活跃 / 好友白名单 / 记忆标题）、`handleCommand` 两处 + `sendReply` 走 `channelFor`；`index.js` 6 处：引入两模块、`wechatCfg()`、建实例、注入 `ChatGateway`、启动通道与入站服务 + 卸载清理 |
| `patch-fish-soul.mjs` | 注册 `patchWechatTransport()`（`--only wechat-transport`），整文件走「已存在但与资产不一致就先备份再覆盖」的幂等写法 |
| `audit-upstream.mjs` | `rows` 加 P9：20 处锚点走 `auditHunks`，两个新文件走 `auditNewFile`（这两个文件**有意不加 `FS-` 标记**，否则产物与现装字节不一致；marker 用文件自带文案「微信入站口（本机回环）」「微信通道适配器（本机回环）」） |
| `tools/gen-patch-docs.mjs` | `GROUPS` 加 P9，`whole` 支持数组（一组挂两个新文件） |
| `README.md`、`AGENTS.md`、`docs/patches.md` | 组表补 P9、`--only` 列表补 `wechat-transport`、处数 92 → 112 锚点 / 4 → 6 个整文件；AGENTS 的体检基线改成「117 - P6 已接管 9 = 仍需 108」 |

**怎么验证**（实跑结果，不是估的）

```powershell
# 1) 上游裸包（npm 解包，gateway 1514 行 / index 1229 行 / 无 wechat 文件）从零打
node patch-fish-soul.mjs --root <裸包>
# 结果：改了 126 处，漂移 0，失败 0，冒烟 import 通过

# 2) 打完再 check 一次（幂等）
node patch-fish-soul.mjs --root <裸包> --check
# 结果：改了 0 处，已打过 126 处，漂移 0，失败 0

# 3) 与现装插件逐文件对比（确认仓库产物 = 线上一份）
# gateway.js / index.js：sha256 全一致
# wechat-inbound.js / channels/wechat.js：内容逐字节一致，仅换行不同（现装那两个文件是当初手工写的 CRLF，
# 仓库按 .gitattributes 的 eol=lf 以 LF 入库；Node 加载无差异）

# 4) 体检
node audit-upstream.mjs --brief
# 结果：仍需 108 / 可退役 9 / 漂移 0
```

**重启之后要确认的**：重启 DSH 后 `11233`（入站）与 `11234`（出站回执）两个端口在监听，微信侧发一条消息应落在「微信·嘉新（主人）」会话里、由希希接话；若仍掉回「未分组」，先看 `bridge-config.json` 的 `fishSoul.inboundUrl` 与 `wechatagent.json` 的 `wechat.brain` 是否被重装冲掉。

**回滚**：删掉 `lib/wechat-inbound.js`、`lib/channels/wechat.js`，再 `node patch-fish-soul.mjs --only wechat-transport --check` 确认无残留锚点；或直接用打补丁前自动备份的整份 `lib/`（`~/.dsh/backup/fish-soul-patch-<时间戳>`）覆盖回去。

---

## 适配上游 0.15.36：五处锚点重指、P6 整组退役、P8 补进体检（0.15.33 → 0.15.36）

**为什么改**：上游 0.15.36 动了五处——① 抖音私信自己会发卡片了（`sendReply` 里 `sendDouyin(row, text, images, convId)` 原生带图带会话 ID）；② 人格卡告警、③ 统一日志、④ 分平台限额（`platformOf` 从两档改三档，把 `douyin` 单列）；⑤ 抖音原生卡片分享（life.js 的 `share.intent.` 一套）。其中 ①⑤ 直接把我们两段补丁吸收掉了，④ 把 P7 的一处锚点整行改写，P8 还有 13 处锚点本来就是「前序补丁写进去的代码」，体检脚本一直把它们当漂移误报。这次一次性把锚点按 0.15.36 重指、把上游接管的拆掉，并让体检脚本能认出「链上前序」与「整文件新增」。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/dm-hunks.json` · P5（22 处） | `gw-dm-session-methods / send / reply / silent` 四处锚点按 0.15.36 的 `sendReply` 重写（`convId` 在 1580 行、`forceDouyin` 1586、`row` 1587）；**删掉自建的 `sendDouyinDm`**，改走上游原生 `sendDouyin(row, text, images, convId)`；投递结果记到 `st.douyinSent`；新增 `gw-dm-session-quiet`（只发表情的那一轮静默处理） |
| `assets/share-hunks.json` · P6（9 处） | 上游已在 life.js 用 `share.intent.` + `douyinShareTarget` 自己做「刷到视频 → 抖音原生卡片私信」→ **整组退役**：9 处都写上 `upstreamFixed.present` + `upstreamFixedIn: lib/life.js`，`patch-fish-soul.mjs` 运行时直接跳过，不再维护、也不跟版本 |
| `assets/wechat-hunks.json` · P7（26 处） | `W14` 锚点改成 0.15.36 的三档 `platformOf` 单行（保留 `douyin` 分支）再插 `wechat` 分支，配额按平台分开算；`W23` 补 `dependsOn: W25/W26`（它的锚点本来就是那两处写进去的微信出站段，不该单独判漂移） |
| `assets/wechat-pane-hunks.json` · P8（22 处） | 13 处补 `dependsOn`：`W29` 挂 `W25`（微信出站段）、`W32–W38` 挂 `meme-bridge`（锚点在 P1 改造过的 `stickers.js` 里）、`W39–W42` 挂 `meme-bridge`（整个 `meme-bridge.js` 由 P1 新增）、`W46` 挂前序页签（`TAB_KEYS` 里 qq / bili / douyin 是补丁加的） |
| `patch-fish-soul.mjs` | 三段「上游已实现」运行时退役：QQ 页那块 dsh-meme 开关、抖音私信带图 / 带会话 ID 5 处、P6 整组；抖音私信改走上游 `sendDouyin`，`sendDouyinDm` 引用清零 |
| `assets/plugins-route.js` | `PATCH_GROUPS` 补上 **P8 组（22 项）**——之前设置页只显示 P1–P7，P8 的补丁在页面上看不见；`P6` 整组标 `upstream`（显示「上游已接管」而不是「没打」）；`P5` 补 `triggerDouyinProactive`；`P1` 开关项加 `absent` 判定；`P2 / P3 / P5` 多项判定串改成实装代码原样 |
| `audit-upstream.mjs` | 补上 P8（`wechat-pane-hunks.json`）——之前只跑 P1–P7，P8 的 22 处从来没跟上游对过表；文件级判定加一条：上游没有 `lib/meme-bridge.js` 这类「补丁新增的整文件」且该条有 `dependsOn` 时，判「跟着前序补丁走」，不再算漂移 |
| `docs/patches.md`、`README.md` | 重生成（92 处锚点 + P1 的 22 处内联 + 4 个整文件模块），标题补 P8，README 里 P5 21→22、P7 22→26、总数 86→92 一并校正 |
| `reports/upstream-compatibility.md` | 对 0.15.36 重生成：**86 处仍需、9 处可退役、漂移 0** |

**怎么验证**（都是实跑过的，不是估的）

```powershell
# 1) 干净 0.15.36 副本上从零打（不是 --check，链式补丁才会生效）
npm pack dsh-fish-soul@0.15.36 --pack-destination .	emp
node patch-fish-soul.mjs --root .	emp36-clean
# 期望：改了 104 处 / 已打过 0 处 / 上游已实现·自动退役 3 段 / 漂移 0 / 失败 0

# 2) 对上游体检（含 P8）
node audit-upstream.mjs --version 0.15.36
# 期望：P1–P8 全部漂移 0；P6 显示「整组可退役」，其余「继续用」

# 3) 设置页探针（打到 0.15.36 副本上跑）
# 期望：total 84 done 73 retired 11 todo 0；P7 23/23、P8 22/22
node tools/gen-patch-docs.mjs --check
# 期望：✓ docs/patches.md 与 JSON 一致（92 处锚点）
```

**没动的地方（省得后来人重复排查）**：P1 那 5 处「排在 P5 前面、用到后面才打进去的函数」的旧疑点，这次在 0.15.36 干净副本上实打是漂移 0、失败 0 —— 那是体检脚本静态看锚点的误报，不是顺序问题，所以没去调顺序；P2 与本次升级无关，一处没动。

**怎么回滚**：`git revert` 这一次提交即可（只动 `assets/*-hunks.json`、`patch-fish-soul.mjs`、`assets/plugins-route.js`、`audit-upstream.mjs`、文档与报告，不碰上游源码）。回滚后本机已打的补丁不用管——`node patch-fish-soul.mjs --check` 会按旧锚点报漂移，按报错那几处手动回退或重装 0.15.33 再打。

---

## 平台 → 微信设置页：说清哪些设置要 WechatAgent 侧配、哪些这边配就生效 + 微信表情只发动图（W27–W48）

**为什么改**：主人反馈两件事。① 设置里没有「微信」这一处能管的地方：微信侧的开关、地址、群聊、掉线重连全在 WechatAgent 那边，而人格 / 记忆 / 黑话 / 主动开口却在这边，实际用时根本分不清「我刚改的这个到底生效没有」，改了半天不生效也不知道该去哪儿改。② 希希发的表情包在 DSH 里是动的，一进微信就变成静态图：微信只认 GIF 动图，上游挑表情是「按感觉 / 按描述」挑第一张能用的，挑到 PNG / JPG 就只能当静态图发出去，看起来像「表情坏了」。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/client.wechat.js` · 新文件 | 设置 → 平台 → 「微信」子页。页内把设置分成两组：**这边改就生效**（人格卡 / 别名认人、记忆与存档读写、黑话共桶、主动开口冷却与配额、表情动图两项）；**必须去 WechatAgent 侧改**（微信收发通道、登录态与重连、群聊开关、出站转发地址与端口、图片文件上行、朋友圈等微信独有能力），并注明 soul 侧不保存那部分配置 |
| `assets/wechat-pane-hunks.json` · W27–W48（22 处） | `config-schema.js` 加 `stickerAnimatedFirst`（默认 **开**）/ `stickerAnimatedStrict`（默认 **关**）；`gateway.js` 加 `wechatStickerPrefs()` 并在两条挑表情的出站路径上透传；`stickers.js` 的 `resolveFeelRefs` / `pickByFeel` / `resolveMemeTags` / `pickFromMeme` 收 `animatedFirst` / `animatedStrict`，动图排前面、严格模式挑不到就不发；`meme-bridge.js` 加 `isGif` / `usable`，要动图时多拉候选、GIF 优先、严格模式不回退，返回 `animated` 标记；`routes.js` 加 `wechatState()` + `POST /channels/wechat-config`，`/channels/state` 回显里带 `wechat`；`client.js` 页签短名 / 子页签 / 轮询 / 渲染接上微信页 |
| `tools/gen-patch-docs.mjs` | GROUPS 加 P8（`wechat-pane`），`docs/patches.md` 重新生成（90 处锚点） |

**怎么验证**

```powershell
node patch-fish-soul.mjs --only wechat-pane   # 期望：改了 23 处（含新文件）、失败 0；再跑一次应「已打过 23 处、改了 0 处」
node patch-fish-soul.mjs --check             # 期望：全部已打过、漂移 0、失败 0
```

重启 DSH 后：设置 → 平台 下出现「微信」，两组清单可对照着改；打开「先挑动图」后，微信里收到的表情应当是动的（`fish-soul-debug.log` 里挑图结果带 `animated: true`）。想彻底不发静态图，把「挑不到动图就不发」也打开。

**回滚**：从 `~/.dsh/backup/fish-soul-patch-<时间戳>/` 还原 6 个 `lib/*.js`，删掉 `lib/client.wechat.js`，重跑 `--check`。

---

## 微信「说的比收到的多」：一轮多条助手消息以前被覆盖，只剩最后一条（W26）

**为什么改**：主人在微信上反馈「DSH 里明明有好几条，微信实际收到的少了几条」。查会话记录（`sessions/.../session.v4.jsonl.zstd`）发现 DSH 一轮里 `assistant/message` 会出现不止一条（模型分步输出、续写重试），而上游 `ChatGateway.onSessionEvent` 收的是覆盖赋值 `st.text = text` —— 后一条一进来，前一条已经说出口的正文直接被顶掉。`turn/end` 只拿得到最后一条，于是 `sendReply` 只发了最后一句：微信 / QQ 端看起来就是「少了几条」，DSH 会话里却一条不少。

实测（本机 12 轮微信对话）：第 1、4、8、10、11 轮各有 2 条助手消息，「在呢在呢」「对呀」「你爹啊」「你是肥鱼啊」「我啊 / 我是希希啊」全部没发出去。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/wechat-hunks.json` · 新增 W26 | `lib/gateway.js` 的 `assistant/message` 分支：改为按 `message.id` 累积到 `st.said`，再按顺序用空行拼成 `st.text`；`interrupted` 时连 `said` 一起清空（保持「被打断的这一轮不发」的原语义）；图片同样累积并限 10 张 |
| `docs/patches.md` | 由 `tools/gen-patch-docs.mjs` 重新生成（68 处锚点） |

**怎么验证**

```powershell
node patch-fish-soul.mjs --only wechat   # 期望：✓ 本处 + 已打过 25 处 + 失败 0
```

重启 DSH 后，微信里同一轮出现多条回复时应该一条不落；`fish-soul-debug.log` 里同一次 `turn/end` 下会出现 `seg=0 / seg=1 / seg=2…` 多行 `sent`（以前恒定只有 `seg=0`）。顺带 `turn/end` 的 `textLen` 会等于该轮所有助手消息拼接后的长度。

**回滚**：把 W26 从 `wechat-hunks.json` 删掉，从 `~/.dsh/backup/fish-soul-patch-<时间戳>/` 还原 `lib/gateway.js`（或重装插件），重跑 `--check`。

---

## 表情包设置页：借库开关从 QQ 页搬过来 + 修「永远显示关」的老 bug

**为什么改**：P1 的「借 dsh-meme 的表情库」开关原先挂在 QQ 设置页，可表情包本身的设置（B 站小表情、收藏、导入的图）都在「日常 → 表情包」页，开关落在 QQ 页既难找、也割裂。更实际的问题是那段读的是 `qq.stickers?.meme`——多套了一层 `qq`，真正落盘的是顶层 `stickers.meme`，于是取值恒为 `undefined`，界面永远显示关闭：用户以为没开，其实配置里可能早就开着。此外开着开关时，应当让人知道「表情包怎么挑」这套东西以 dsh-meme 那边为准。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `patch-fish-soul.mjs` · P1 第 13 处 | QQ 设置页那段 Row 整段替换为一行指路注释（`搬到「日常 → 表情包」页了`），不再渲染开关 |
| `patch-fish-soul.mjs` · 新增第 14 处 | `client.soul.js` 的 `StickerShelf` 里加 `const memeOn = cfg.meme === true;`——改读顶层 `stickers.meme`，上面那个「永远是关」的 bug 随之一并修掉 |
| `patch-fish-soul.mjs` · 新增第 15 处 | 表情包页 `Group({ title: "表情包" })` 内加借库开关 Row；`memeOn` 为真时多一行「表情包配置看 dsh-meme 设置」，关着时不出现，视觉与原版一致 |
| `assets/plugins-route.js` | P1 探针同步：原 `client.js` 条的判定串换成新的指路注释，另加 `client.soul.js` 一条 |
| `docs/patches.md` | P1 清单 13 处 → 15 处，补上 `client.soul.js` 两处与开关新位置 |

**怎么验证**

```powershell
node patch-fish-soul.mjs --check --root <本机插件>   # 期望：已打过 89、漂移 0、失败 0
```

重启 DSH 后看「日常 → 表情包」：应出现「借 dsh-meme 的表情库」；开启后下方多一行「表情包配置看 dsh-meme 设置」；QQ 设置页不再有这个开关。此前已实装的「`[表情: 描述]` 出站转真图」（`resolveMemeTags`）不受本次搬移影响，继续生效。

**回滚**：去掉新增的第 14、15 两处锚点替换，把第 13 处恢复成原 Row 串（脚本内保留原文），`client.soul.js` 从备份还原后重跑 `--check`。

---

## 补丁被「整包重装」冲掉之后：加一道启动前体检

**为什么改**：2026-11-11 凌晨把 0.15.32 换成 0.15.33 时，只把 profile `package.json` 里的版本号改成 `0.15.33`、直接把干净源码铺进 `node_modules`，**没有让 pnpm 重算 `pnpm-lock.yaml`**。之后重开 DSH，启动阶段的依赖安装发现「声明的 0.15.33」与「lock 里的 0.15.32」不一致，就把整个 `dsh-fish-soul` 按 registry tarball 重装了一遍 —— 80 处补丁被整包覆盖，`--check` 从「已打 80」掉到「已打 0」，界面不报错，只是功能静默消失。

排查时先排除了两个常见误判：`@chendaleiq/dsh-plugin-auto-update` 的 `packages` 白名单里**没有** `dsh-fish-soul`，它的 6 小时周期不会碰这个包；`profile` 的 `package.json` 也没有再被写入 BOM。真正的触发点是**三处版本不一致**（profile 声明 / pnpm-lock 锁定 / 装好的包里 `package.json`）。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `tools/verify-install.mjs` · 新增 | 一键体检：比对三处版本是否完全一致，并调用 `patch-fish-soul.mjs --check` 汇总补丁在位情况；不一致时直接给出「先统一版本 → 再重跑 patch」的两步处方。`--json` 供脚本消费，退出码 0 健康 / 1 有风险 / 2 体检失败 |
| `package.json` · scripts | 新增 `npm run verify` |
| `AGENTS.md` §2 | 「固定三步」扩为「固定四步」，加 ④ 体检命令与判读说明（本机文档，已在 `.gitignore`） |
| `AGENTS.md` §6 | 新增硬规则：手改版本号却不同步 lock，重开 DSH 必被整包重装；升版本必须走正常安装，装完再打补丁（本机文档，已在 `.gitignore`） |

**怎么验证**

```powershell
node tools/verify-install.mjs            # 期望：三行 ✓、结论「健康」、退出码 0
node tools/verify-install.mjs --json     # 机器可读
node patch-fish-soul.mjs --check --root <本机插件>   # 改 0 / 已打 80 / 漂移 0 / 失败 0
```

**回滚**：本次只新增体检脚本与文档，不改任何补丁锚点；回滚只需删掉 `tools/verify-install.mjs` 与对应文档段落。

---

## P7 微信互通进补丁仓 · 顺带修掉「CRLF 文件永远打不上」

**为什么改**：微信（WechatAgent）↔ 人格记忆互通这一整套改动原先只在**本机真身里**手改过，补丁仓里一处都没有 —— 重装、换机、上游发版都会**整块功能静默消失**（微信侧还会退化成把微信 id 当 QQ 号查人）。这一轮把它收成 P7 组 21 处锚点，并顺手揪出两处会让「全新安装打不上」的底层坑。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/wechat-hunks.json` · 新增（22 处） | P7 组锚点：`chat-archive`（通道归一化 + `sample()` 同口径）3 处 / `db`（`person_wechat_alias` 表、老库补建、认人四函数）3 处 / `gateway-util`（微信通道判定、平台识别、中文名与群口径）3 处 / `gateway`（微信不并进 QQ 会话）1 处 / `index`（引入认人 API、取人取群、重启重建会话、入站认人）4 处 / `life`（主动开口配额算独立平台）1 处 / `routes-soul`（`/chat-archive/recent` 与 `/chat-archive/append`，白名单放行微信）1 处 / `slang`（认人 API、共桶选择、读取回退、两处写入）5 处 / `soul-memory`（通道种类识别认得出微信）1 处 |
| `patch-fish-soul.mjs` · `patchHunks()` | **换行自适应**：目标文件是 CRLF 时（`lib/slang.js` 这类被 Windows 编辑器动过换行的），模板里的 `\n` 直接 `includes` 永远不中 —— 全新安装会被判「锚点过期」直接停手，已打过也认不出来。现在按目标文件自己的换行风格把 `old` / `new` / `marker` / `upgradeOld` 现算一遍再比，判定与写入用同一份口径 |
| `patch-fish-soul.mjs` · 新增 `patchWechat()` | 注册 P7 组（`--only wechat` 可单跑），对着 `assets/wechat-hunks.json` 逐处替换，三条硬边界写进注释：不动 `person` 表结构、不让微信会话并入 QQ、不主动发消息 |
| `assets/plugins-route.js` | `PATCH_GROUPS` 增 P7 组（23 条探针，覆盖 9 个真身文件的微信改造），版本戳 `FS-PLUGINS-ROUTE v4` → `v5`；「设置 → 系统 → 个人插件」页会显示 P7 每组打了几处 |
| `tools/gen-patch-docs.mjs` · `GROUPS` | 登记 P7，标题与合计从「P1–P6 / 42 处」改为「P1–P7 / 63 处」 |

**marker 共用这个坑再补一刀**：`slang` 那两处「手动合并 / 外部导入」写的是同一行共桶语句，`keyAddedLine` 取出来的新增行一模一样 —— 兄弟那条打完，另一条会被判「已打过」**漏改一整块**。解决办法是让两条的 `marker` 各自带上**后面紧邻的那行差异**（`return d;` vs `return { terms: … }`），既能区分归属，又是单文件内唯一。

**怎么验证**

```powershell
node patch-fish-soul.mjs --check --root <本机插件>   # 改 0 / 已打 22 / 漂移 0 / 失败 0
node patch-fish-soul.mjs --root <0.15.32 干净源码>   # 全新安装 22 处，装完与本机逐字节一致（忽略换行）
node patch-fish-soul.mjs --check --root <同上>       # 幂等：改 0 / 已打 22
node tools/gen-patch-docs.mjs --check                # docs/patches.md 与 JSON 一致（64 处锚点）
```

**回滚**：`git -C <插件目录> checkout lib/`（本机是 `~/.dsh/profiles/desktop/node_modules/dsh-fish-soul`），或把 `~/.dsh/backup/fish-soul-patch-*` 里最近一次的备份覆盖回去；只撤 P7 就按 `docs/patches.md` 里 P7 那 8 个文件逐处反向替换。

---

## 锚点跟上 0.15.32 · 补丁仓重装也不漏打（新增 `sayViaSession` 两处）

**为什么改**：上游 0.15.32 把几段代码重写了排版，补丁仓里 3 处锚点对不上（`gw-dm-session-reply` / `share-social-import` / `share-social-method`）——**本机已经打过所以看不出来，一旦重装或换机就装不上**。顺带查出一个更隐蔽的问题：同一个文件里几条补丁**共用同一个 marker** 时，「兄弟那条打过了」会被当成「我这条也打过了」，全新安装会**悄悄漏打一整块功能**（`forceDouyin` 那轮、`douyinSilent` 标记就漏过）。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/dm-hunks.json` · `gw-dm-session-reply` | `old` 换成 0.15.32 干净源码的现状（上游还在，只是换了排版）；`new` 补回开头 `const bound` / `if (bound === undefined)` 两行——旧 `new` 不含这两行，直接替换会把守卫删掉 |
| `assets/share-hunks.json` · `share-social-import` / `share-social-method` | 加 `dependsOn`：这两段的锚点是**前序补丁写进去的**（上游本来没有），不该拿去和上游源码比对 |
| `audit-upstream.mjs` | 判定链加一支：有 `dependsOn` 的直接判 `NEEDED`（锚点由前面的补丁写入，不参与漂移判定） |
| `patch-fish-soul.mjs` | 新增 `markerOwners`：统计同一文件里「这段文字被几条补丁的 old/new 用到」，只有**独占**才算打过；共用或被兄弟补丁蹭到的，改用这条补丁最长的一句新增内容（`keyAddedLine`）复核，对不上就继续打 |
| `assets/dm-hunks.json` · 新增 `dm-session-social-field` / `dm-session-wire` | 补上 `sayViaSession` 链路（`douyin-social.js` 存下来 + `index.js` 接到 `gateway.triggerDouyinProactive`）。这两处本机早就有、补丁仓里却**没有**，重装后「主动私信那句话由会话来说」会静默退回插件自己发 |
| `dm-http-social` | 构造参数顺手带上 `sayViaSession`（和 `http` 同一条补丁一次改完，避免两条补丁抢同一行锚点） |
| `docs/patches.md` / `README.md` / `reports/upstream-compatibility.md` | 由 `tools/gen-patch-docs.mjs` 重新生成，处数 40 → 42（dm 组 19 → 21） |

**怎么验证**

```powershell
node audit-upstream.mjs --brief --explain            # 0 可退役 / 45 仍需 / 0 漂移
node patch-fish-soul.mjs --check --root <本机插件>    # 改 0 / 已打 58 / 漂移 0 / 失败 0
node patch-fish-soul.mjs --root <0.15.32 干净源码>    # 全新安装 58 处，装完与本机逐字节一致
node patch-fish-soul.mjs --check --root <同上>        # 幂等：改 0 / 已打 58
```

---

## 工具与文档 · 判完兼容要能说人话（`audit --explain` + `AGENTS.md` §8）

**为什么改**：只看「漂移 3 处」等于没说——用户要知道的是**上游到底动了什么**才导致补丁不兼容。原来 `--explain` 不存在，Agent 只能自己啃 `-hunks.json` 和上游源码，或者干巴巴回一句「3 处锚点失配」，等于把问题又丢回去。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `audit-upstream.mjs --explain`（新增） | 把每个漂移锚点逐行对齐到上游文件，按命中比例翻译成人话（≥85% 只是前后被塞了新东西 / ≥50% 改了几行 / >0 基本重写 / 0 整段找不到），并成对列出 `-` 补丁原写法 / `+` 上游现状；配 `--brief` 时直接输出成人能读的几行 |
| 对齐细节 | 差异片段**从首个不同字符处开窗**（否则两行前 100 字符常常一样，看不出改了什么）；命中率 <60% 时不列逐行对比（滑窗会落错位置），改为提示搜函数名；两行毫无共同词时标「已对不上，多半整体挪位」 |
| `--from` 口径 | `--from` 比的是本机已装那份，不是上游源码，解释里明确加注「这是本机停在旧模板，补 `upgradeOld` 即可」，避免被误读成上游改版 |
| `AGENTS.md` §2 / §3 / §8 | 三步命令改为 `--brief --explain`；回报口径从三样变四样（多一段通俗解释）；§8 给出「上游改了什么」的三句写法（动了哪 → 原来/现在 → 所以怎么办）、禁用黑话、附真实口吻示例 |
| `README.md` | 上游体检命令表补 `--explain` 一行 |
| `--json` | `patches[]` 显式投影 `group/id/title/status/detail`，不再把 `file`/`old` 原文塞进 JSON（体积翻倍且 Agent 用不上） |

**怎么验证**

```powershell
node audit-upstream.mjs --brief --explain                     # 例：gw-dm-session-reply → 上游改动了这段里的几行（第 1395 行附近，6 行还剩 4 行）
node audit-upstream.mjs --explain --from <本机插件目录>        # 带「本机停在旧模板」注解
node audit-upstream.mjs --explain --out reports/upstream-compatibility.md   # 报告里多一节「上游改了什么（通俗版）」
node --check audit-upstream.mjs
```

---

## 工具与文档 · 上游更新时判兼容（`AGENTS.md` + `audit --brief`）

**为什么改**：上游一更新，需要一眼判出「哪些补丁还有用、哪些锚点过期、本机这份要不要动」。原来只能读脚本源码 + 40 行报告，判断成本高、结论口径还容易混。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `AGENTS.md`（新增） | 给 Agent 的作业单：触发语 → 固定三步命令 → 决策矩阵 → 六组判定来源 → DRIFT 修复 SOP → 硬规则与已知盲点 → 输出模板 |
| `audit-upstream.mjs --brief`（新增） | 只打「一句话结论 + 要处理的 id」，判兼容首选；有漂移时退出码 2 |
| `audit-upstream.mjs` 判定顺序 | 把「补丁已在位（`new` / `upgradeOld`）」提到 `upstreamFixed` 之前，避免 `--from` 已打补丁目录时被自身标记骗成「上游已实现」→ 整组假退役 |
| `README.md` | 上游体检节补 `--brief` 命令与 `AGENTS.md` 入口，仓库内容清单加一行 |

**怎么验证**

```powershell
node audit-upstream.mjs --brief                       # npm 那份：一句话结论
node audit-upstream.mjs --brief --from <本机插件目录> # 本机那份：能看出「补丁在位但模板旧」
node patch-fish-soul.mjs --check --root <本机插件目录> # 只读，末尾「结果：…」
```

三份结论口径不同是设计如此：判退役看 npm 干净源码，判本机在位看 `--check`，判「本机模板是否落后」看 `--from`。

---

## P6 · 刷到的视频改发「视频卡片」（新增，`assets/share-hunks.json` 9 处）

**为什么改**：原来「刷到有意思的就发给你」只是把 `https://...` 链接加一句感受甩到 QQ / 抖音会话里；
抖音自己有一套原生分享面板，能把视频做成**卡片**发出去，观感和在抖音里直接转发一致。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `life.js` `queueShare` | 除链接外多收 `videoId`；抖音目标时把这条视频的信息（id/标题/文案/作者/感受）序列化进 `reason`（`FS-SHARE-CARD`） |
| `life.js` `deliverOne` | 刷到的分享**先发卡片**（调 `douyinShareCard`），卡片不通才退回原来的「发链接」文案 |
| `life.js` `parseShareCard` | 新函数，认 `reason` 里存的卡片信息，并顺手拼出退回用链接文案 |
| `index.js` | 注入 `douyinShareCard: (card) => douyinSocial.dmShareBrowsed(card)` |
| `douyin-social.js` | 引入 `shareBrowsedVideo`，新增 `dmShareBrowsed(card)` 方法 |
| `douyin-browse.js` | 刷视频时把这条视频的 `id` 一起交上去（原来只交标题/作者/链接） |

**两条路径分工（用户明确要求）**

| 触发 | 发什么 | 挑视频方式 | 配额 |
| --- | --- | --- | --- |
| 刷视频时「刷到有意思的就发给你」 | **刚刷到的那一条**卡片 | 不按类型搜，也不去池子里另挑（`FS-SHARE-ONLY-BROWSED`） | 主动开口的分享上限：`proactive.shareMaxPerDay`，默认 **2 条/天**，计数存 `share.day` |
| 主动私信时顺手分享 | 一条别人的视频卡片 | 从设置里**你选的那几类**随机挑**一个**类型去搜（`FS-DM-SHARE-ONE-TYPE`），只搜这一类；挑不到就不发，不回落「不限」 | 主动私信自己的配额：`dm.perDay`（**同一个人**一天最多几次）/ `dm.coolHours`（同一个人隔几小时）/ `dm.minGapHours`（两条最短间隔），计数存 `douyin.dm.day` 的 `byName` |

两套配额互不占用：主动私信路径不调用 `queueShare`、不写 `share.day`；刷到分享也不占 dm 的按人次数。

**共同护栏**：都不发她自己发的作品（`FS-DM-SHARE-OTHERS`，三重剔除：作品 id / 视频作者 `sec_uid` = 本人 / 去重）。
刷到那条若是她自己的作品会跳过；读不到她的作品池时**照发**并记一条 warn 日志，不因拉不到池子把功能卡死。

**涉及的设置项**（设置 → 平台 → 抖音 / 主动开口）

- 主动私信：开关「她主动找这些人聊」、要发给谁（互关名单点选）、「默认分享哪类视频」、每人可单独选类型、自己写类型（`类型名=关键词`）
- 刷到分享：主动开口里的「分享视频」开关 + 每天最多几条

**验证**

```bash
node patch-fish-soul.mjs --check        # 应报 P6 已打 9 处、漂移 0
node patch-fish-soul.mjs --only share   # 重跑应 0 改动（幂等）+ 冒烟 import 通过
```

设置 → 系统 → 个人插件 → 「P6 刷到的视频发卡片」可逐处核对状态（已打 / 上游已接管 / 没打）。

---

## P5 · 主动性私信（`assets/dm-hunks.json` 19 处）

- `FS-DM-SESSION`：那一句改由「抖音·某某」会话说出去（`gateway.triggerDouyinProactive` / `sendDouyinDm`，`forceDouyin`），这样 DSH 的抖音对话里能看到这一轮，不再由插件自己点页面发送。
- `FS-DM-SHARE-OTHERS`：分享的视频只从「别人的视频」池取（按类型搜 > 收藏夹 `listcollection` > 推荐流），三重剔除自己作品。
- `FS-DM-SHARE-ONE-TYPE`：选了类型就随机挑**一个**去搜，挑不到这次不发（不回落「不限」）。
- `FS-DM-SHARE-MATCH`：挑之前用 `aweme/detail` 补文案 / 时长 / 点赞，按类型词命中再挑。
- `FS-DM-persona-soul`：补的那句话按她自己的性格写（递人格卡全文 + 锚点 + 最近发过的话），要求换角度、别复用说法。
- `FS-DM-ERR-CALM` / 群聊分组 / 视频类型词表 14 类等其余锚点见 `assets/dm-hunks.json`。

---

## P4 · 设置里列出「个人插件」（`assets/plugins-hunks.json` 5 处 + `assets/plugins-route.js`）

**为什么改**：补丁打在 `node_modules` 里，升级 / 重链会丢，装上之后没有任何地方能看到「现在到底哪几处还在、哪几处被上游接管了」。
所以在设置里加一页只读清单：**设置 → 系统 → 个人插件**，逐组（P1–P6）列出每处状态：已打 / 上游已接管 / 没打 / 文件不在。

| 锚点 | 文件 | 改了什么 |
| --- | --- | --- |
| `client-system-plugins-tab` | `lib/client.js` | 系统设置侧栏多一个「个人插件」子页 |
| `client-installed-plugins-pane` | `lib/client.js` | 清单组件：按组聚合、逐处显示判定结果 |
| `client-plugins-pane-route` | `lib/client.js` | 面板分发里把该子页接到清单组件 |
| `routes-import-plugins` / `routes-mount-plugins` | `lib/routes.js` | 引入并挂上 `/plugins/*` 路由 |

外加新文件 `assets/plugins-route.js` → 插件 `lib/routes-plugins.js`，提供 `GET /plugins/installed`：**纯只读**，不装不卸、不联网、不写任何文件，只把补丁器 `--json` 的结果读出来。
改这个文件必须同步升脚本里的 `PLUGINS_ROUTE_VER`（现 `FS-PLUGINS-ROUTE v4`），否则老文件会被「已存在」挡住。

> 术语：「个人插件」= 本仓库打给 `dsh-fish-soul` 的补丁，**不是** DSH 宿主里安装的那些插件；这一页只列补丁。

**验证**：`node patch-fish-soul.mjs --check` 报 P4 共 5 处已打；打开 设置 → 系统 → 个人插件 能看到 P1–P6 六组与逐处状态。

---

## P3 · 热更新后人格卡 + 记忆块掉线（`assets/index-hunks.json` 2 处）

**现象**：插件重载（升级、装别的插件触发 pnpm 重链、宿主重开插件实例）会把旧 ctx 上挂的人格段释放掉，而会话本体还活着 —— `gateway.ensureSession` 看见 live 就直接 `return`，不再走 setup，于是人格卡和「此刻状态 / Top5 记忆」永久消失，动态页每条都变成「记忆没进这轮」。

| 锚点 | 改了什么 |
| --- | --- |
| `index-remount-our-session` | `noteInteraction` 里每条消息补挂一次（`gateway.isOurSession(agentId)` 判定，只对自家会话生效） |
| `index-remount-map` | `sectionsMounted` 从 `Set` 改 `Map`：记的是 ctx 本身而不是 id，宿主换了 ctx 才重挂、同一 ctx 不重复注册 |

无开关（纯行为修正）。**验证**：`--check` 报 P3 两处已打；重载插件后打开动态页，人格卡与记忆块还在。

---

## P2 · douyin-social —— 回评论发不出 / 图文无 BGM（`assets/douyin-hunks.json` 5 处）

| 文件 | 锚点 | 改了什么 |
| --- | --- | --- |
| `douyin-social.js` | `douyin-comment-visible` | 评论区状态按可见性判定（折叠态不再误判为已打开） |
| `douyin-social.js` | `douyin-note-tab` | 作品详情页只走 note/video 直链 + 点右侧「评论(n)」Tab |
| `douyin-social.js` | `douyin-reply-visible` | 回复只在可见评论条目里找并用真实鼠标点击 |
| `douyin-social.js` | `douyin-music-trace` | BGM 挑歌先滤掉非歌曲条目（0.15.32：配乐不确认就不发布，不再硬兜底） |
| `douyin-social.js` | `douyin-social-header` | douyin-social.js 文件头加补丁标记 |

- 无开关，纯行为修正。
- 0.15.32 起 BGM 挑歌挪到新的 `chooseMusic`：只滤掉非歌曲条目，**配乐不确认就不发布**，不再硬兜底凑一条。
- 文件头那处只写一行 `FS-` 标记，用来让 `--check` 与 `audit-upstream.mjs` 一眼认出这是打过补丁的副本。
- **验证**：`--check` 报 P2 五处已打；`lib/douyin-social.js` 首部能看到标记行。

---

## P1 · 借 dsh-meme 的表情库（整文件 `assets/meme-bridge.js` + 脚本内联 13 处）

**改了什么**：新增 `lib/meme-bridge.js`，通过 `ctx.get('dshMeme')` 接上 dsh-meme 的**只读**取图服务（只读不写，不碰对方的数据）；文件已存在且内容一致时跳过（幂等）。这一组**没有 `*-hunks.json`**，另外 13 处接线直接写在 `patch-fish-soul.mjs` 的 `patchMeme()` 里（`stickers.js` 5 处 / `index.js` 4 处 / `gateway.js`、`config-schema.js`、`routes-v07.js`、`client.js` 各 1 处），逐处清单见 [`docs/patches.md`](docs/patches.md#p1--借-dsh-meme-的表情库--only-meme13-处--1-个新文件)。

- **开关**：设置 → 表情包 → 「用 dsh-meme 的表情库」。
- **上游状态**：🟡 仍需（上游未接入 dsh-meme）。
- **验证 / 回滚**：`--check` 报 P1 已落地；不想用就关开关，或删掉 `lib/meme-bridge.js` 后重跑补丁。

---

## 回滚

1. 单组回滚：把 `lib/` 下对应文件从 `%DSH_ROOT%\backup\fish-soul-patch-<时间戳>\` 拷回。
2. 关功能而不用回滚代码：设置 → 平台 → 抖音 里关掉「她主动找这些人聊」/ 主动开口里关掉「分享视频」。
3. 插件自动更新后补丁会丢，重跑 `node patch-fish-soul.mjs` 即可（按锚点重新打，不会回退上游版本）。

---

## 提交索引

| 提交 | 内容 |
| --- | --- |
| `f958514` | 两条路径分工：刷到发刚刷那条（不按类型搜）；主动私信才按选的类型挑一个搜 |
| `c5f8225` | 刷到的分享改发视频卡片；个人插件页新增 P6 组；README 补说明 |
| `e9058a2` | 分享不发自她自己的作品（别人的视频池 + 三重剔除） |
| `da2327b` | 主动私信改走「抖音·某某」会话，DSH 里才看得到 |
| `83bd79f` | 补的那句话不再瞎编视频内容（递真实作品信息） |
| `0b3aa0d` | 分享面板判定 / 详情页重试 / 好友行直点分享 |
| `a20b4c9` / `0b657a4` | P4：系统设置列出已装插件（只读清单）；明确「个人插件」= 本插件补丁 |
| `02cb07c` | P3：热更新后人格卡 + 记忆块不再掉线（锚点化） |
| `0dadd6c` | P2：评论区状态按可见性判定，折叠态不再误报已展开 |
| `8b15209` / `05f4fca` | P2：BGM 改抓推荐列表；0.15.32 适配到 `chooseMusic`（不确认不发布） |
| `4a1d899` | P1：归档 0.15.31 的 `meme-bridge` 补丁与抖音修复，附兼容体检 |

---

## P10 修复：平台设置页四个子页全挂 —— `wechat-master-07` 调了一个没定义的函数

**现象**：设置 → 平台，QQ / B站 / 抖音 / 微信 四个子页全部读不到数据（微信页连内容都不出来）。

**根因**：`wechat-master-07` 往 `lib/routes.js` 里写了两处 `safeDedicatedWorkspace()`，但这两个符号从来没有被定义过。
上游把工作区函数从 `dedicatedWorkspacePath` 换名、改由 `gateway.js` 导出后，补丁只跟着改了 import，
忘了补丁自己包装的那层 helper 没有落地。于是 `wechatState()` 里 `blank` 对象一构造就抛 `ReferenceError`，
而 `wechatState()` 挂在 `GET /channels/state` 的返回体上（`wechat: wechatState()`）——
坏掉的正好是四个子页共用的那一个接口，所以四个页一起失效。

**改了什么**

| 位置 | 改动 |
| --- | --- |
| `assets/wechat-master-hunks.json` → `wechat-master-07` | `new` 里随补丁一起定义 `safeDedicatedWorkspace`（`try { dedicatedWorkspacePath() ?? '' } catch { '' }`，取不到就当空串，不让整条 `/channels/state` 变 500）；带 `upgradeOld`，已经打过旧版的机器自动升到新版，不会两段并存 |
| 同上 `note` | 记下「helper 必须随补丁落地」，避免下次上游再换导出时重犯 |

**验证**（stub 驱动 `registerRoutes` 的 prefix handler，真跑 `GET /channels/state`）

```text
status 200
top keys ok,masterQqUin,qq,bili,douyin,wechat,sessions
wechat.masterTakeover = true
wechat.masterSession  = { masterId: "853200206", expectedWorkspace: "%DSH_ROOT%\fish-soul\workspace", reason: "还没有「微信·嘉新（主人）」这条会话…" }
wechat.sticker / wechat.interject 字段齐全
```

`node patch-fish-soul.mjs --check` → 已打 134 处、漂移 0、失败 0。

## P10 补记：「个人插件」清单里 4 处误报「没打」

修完 `/channels/state` 后，设置 → 系统 → 个人插件 仍显示 `68/84、待打 4`，让人以为补丁漏了。
查下来是清单自己的核对串（`routes-plugins.js` 的 `PATCH_GROUPS[].p`）跟不上代码演进，属假阴性，补丁其实都在：

| 组 | 项 | 旧核对串（已对不上） | 现改 |
| --- | --- | --- | --- |
| P3 | 自家会话每条消息补挂人格段 | `if (gateway?.isOurSession(agentId) === true) mountSectionsFor(payload?.agent);` | `if (person !== null) mountSectionsFor(payload?.agent);` |
| P8 | meme-bridge：入参说明补动图两项 | `@returns` 里少了 `viaPool?: boolean` | 补上 `viaPool` |
| P8 | meme-bridge：要动图时多拉候选 | 旧三元表达式写法 | `const gif = memes.find((m) => usable(m) && isGif(m.path));` |
| P8 | client：页签短名加「微信」 | `TAB_KEYS` 末尾当时没有 `diag: "志"` | 补上 `diag` |

核对口径从「整行一字不差」放宽到「抓到该行稳定特征」，以后上游在同一行加字段不会再误报。
改完实测：`done 72 / retired 12 / todo 0 / total 84`。

## W5 发送残留自愈（鲸鱼侧 bridge/bg_sender.py）

现象：群里希希既不插话也不回复，私聊也哑火；桥日志是 `delivery failed reason=input_not_empty` +
`发送暂停：目标输入框已有草稿`。

根因：点完发送按钮后正文仍留在输入框（这次点击没生效），`send()` 直接 `return False, "residue_left"`
收工；正文就此变成草稿，下一次发送在入口被判脏框 `input_not_empty` 永久拒发 —— 该会话从此一条也发不出去。
W3 probe-clean 只认「鲸」这一种探测残留，覆盖不到「本条正文自己变成残留」这条路径。

修法（两段替换，标记 `WHALE-RESIDUE-CLEAN`）：

| 段 | 位置 | 行为 |
| --- | --- | --- |
| W5a | `send()` 点发送后的校验循环 | `residue_left` 前按框内内容分流：空框（UIA 慢一拍）算已发；框内就是本条正文 → `_clear_composer` 后重打重发一次，仍失败报 `send_not_effective`；框内是别人打的字 → 照旧 `residue_left` |
| W5b | `send()` 入口非空判定 | 残留正文 strip 后等于本条待发正文 → 清框继续发，不再 `input_not_empty`；清不掉才报 `input_dirty` |

固化：`assets/whalegirl/residue-send-{old,new}.py`、`residue-in-{old,new}.py`，
`node patch-whalegirl.mjs --only residue` 一键重放。已验证：用「W3 已打 / W5 未打」的构造文件跑一遍，
重放结果与现网 `bridge/bg_sender.py` 逐字节一致。

生效需重启鲸鱼 python 桥（8899 出站口由它开）。
