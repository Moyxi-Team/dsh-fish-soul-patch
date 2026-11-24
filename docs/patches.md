# 补丁逐处清单（P1–P34）

> **本文件由 `tools/gen-patch-docs.mjs` 根据 `assets/*-hunks.json` 生成，请勿手改。**
> 锚点增删后跑 `node tools/gen-patch-docs.mjs` 重生成；`--check` 可校验是否与 JSON 一致。
> 组级说明、开关位置、配额算法、验证与回滚见 [README.md](../README.md) 与 [CHANGELOG.md](../CHANGELOG.md)，本文件只回答「每一处到底改了什么」。

## 组与 `--only` 对照

| 组 | `--only` 名 | 用途 | 锚点处数 | 整文件模块 | 数据文件 |
| --- | --- | --- | --- | --- | --- |
| P1 | `meme` | 借 dsh-meme 的表情库（只读取图桥） | 22 | `assets/meme-bridge.js` → 插件 `lib/` | 脚本内联（无 JSON） |
| P2 | `douyin` | douyin-social —— 回评论发不出 / 图文无 BGM | 6 | — | `assets/douyin-hunks.json` |
| P3 | `remount` | index —— 热更新后人格卡 + 记忆块掉线 | 3 | — | `assets/index-hunks.json` |
| P4 | `plugins` | 设置 → 系统 → 已装插件 | 5 | `assets/plugins-route.js` → 插件 `lib/` | `assets/plugins-hunks.json` |
| P5 | `dm` | 抖音 —— 主动给互关好友发私信 | 25 | `assets/douyin-proactive.js` → 插件 `lib/` | `assets/dm-hunks.json` |
| P6 | `share` | 刷到有意思的就发给你 → 视频卡片 | 9 | — | `assets/share-hunks.json` |
| P7 | `wechat` | 微信（WechatAgent）↔ 人格记忆互通 | 26 | — | `assets/wechat-hunks.json` |
| P8 | `wechat-pane` | 平台 → 微信设置页 + 表情只发动图 | 28 | `assets/client.wechat.js` → 插件 `lib/` | `assets/wechat-pane-hunks.json` |
| P9 | `wechat-transport` | 微信运输层 —— 出站通道 / 入站口 / 网关挂载 | 24 | `assets/wechat-inbound.js` → 插件 `lib/`<br>`assets/channels.wechat.js` → 插件 `lib/` | `assets/wechat-transport-hunks.json` |
| P10 | `wechat-master` | 微信 —— 主人接管开关 + 静态表情换动图 + 面板状态 | 11 | — | `assets/wechat-master-hunks.json` |
| P11 | `behavior-tone` | 语气收着点 —— 少摆大道理，括号动作只当神态 | 2 | — | `assets/behavior-tone-hunks.json` |
| P12 | `anti-template` | 主动开口别交代来源 —— 去掉「刚看到个 / 听说」套话 | 5 | — | `assets/anti-template-hunks.json` |
| P13 | `wechat-groupname` | 微信群标题用真实群名，不再显示数字群号 | 7 | — | `assets/wechat-groupname-hunks.json` |
| P14 | `moments` | 朋友圈 —— dsh 出文案，鲸鱼只负责点发表 | 2 | `assets/moments.js` → 插件 `lib/` | `assets/moments-hunks.json` |
| P15 | `wechat-voice` | 微信里也能发语音 —— [语音] 标记 + 合成下发 | 4 | — | `assets/wechat-voice-hunks.json` |
| P16 | `wechat-groupmatch` | 群名匹配归一化 —— 带空格 / 符号也能对上 | 1 | — | `assets/wechat-groupmatch-hunks.json` |
| P17 | `wechat-services` | 面板看微信链路状态 + 一键拉起 | 2 | `assets/wechat-services.js` → 插件 `lib/` | `assets/wechat-services-hunks.json` |
| P18 | `proactive-norepeat` | 主动开口别复读 —— 守卫 6 小时 + 主动间隔 3 真实小时 + 理由扰动 | 8 | — | `assets/proactive-norepeat-hunks.json` |
| P19 | `share-talking` | 分享时带上画面与热评，别只丢标题 | 8 | — | `assets/share-talking-hunks.json` |
| P20 | `wechat-consecutive` | 微信连发几条短消息合并成一次发言 | 3 | — | `assets/wechat-consecutive-hunks.json` |
| P21 | `sticker-tagged-img` | 带标签的表情写法在 QQ 侧被当文件名发出，改成正经图片写法 | 1 | — | 脚本内联（无 JSON） |
| P22 | `sticker-action` | 两三个字的括号动作、看不懂的表情包不再单独发一条 | 4 | — | 脚本内联（无 JSON） |
| P23 | `acp-strip` | 内核压缩记账提示漏进正文时剥掉，只剩动作也不单发 | 2 | — | 脚本内联（无 JSON） |
| P24 | `send-chance` | 语音 / 表情的发送概率统一走配置 —— 小数与百分比都认 | 13 | — | `assets/send-chance-hunks.json` |
| P25a | `chatstrict` | 群消息回复被投到私聊 —— 出站严格比对会话 id | 1 | — | `assets/fishsoul/chat-strict-hunks.json` |
| P25b | `wechat-groupset` | 微信群里就地改群设定（接话 / 备注） | 5 | — | `assets/wechat-groupset-hunks.json` |
| P26 | `wechat-sameperson` | 跨群同备注算同一个人 + 群列表就地改设定 | 5 | — | `assets/wechat-sameperson-hunks.json` |
| P27 | `voice-sticker` | 语音 / 表情门控 —— 段内标记都认，一轮只掷一次，点名要就豁免 | 3 | — | 脚本内联（无 JSON） |
| P28 | `voice-must` | 点名要语音时必须真发 | 1 | — | `assets/voice-must-hunks.json` |
| P29 | `voice-trace` | 语音链路埋点 —— 能查为什么这轮没发出去 | 6 | — | `assets/voice-trace-hunks.json` |
| P30 | `voice-noecho` | 别把自己的语音当成对方发来的 | 1 | — | `assets/voice-noecho-hunks.json` |
| P31 | `voice-noself` | 不拿「嗓子哑」这类声音状态推脱 | 4 | — | `assets/voice-noself-hunks.json` |
| P32 | `ctx-recall` | 上下文读不到就回捞持久存档，别静默空跑 | 4 | — | `assets/ctx-recall-hunks.json` |
| P33 | `ctx-selfcheck` | 上下文投影缓存自检并落日志 | 5 | — | `assets/ctx-selfcheck-hunks.json` |
| P34 | `addressing` | 群消息「这话冲谁说的」判定 —— 被点名通道 / 主动插话通道分开，@别人不再当成叫她 | 9 | — | `assets/addressing-hunks.json` |

合计：JSON 锚点 **233 处** + 脚本内联 **10 处**（P1 另计 22 处）；另有整文件投放模块 `meme-bridge.js` / `plugins-route.js` / `douyin-proactive.js` / `client.wechat.js` / `wechat-inbound.js` / `channels/wechat.js` / `moments.js` / `wechat-services.js`。

每处补丁在运行时按四种判定之一处理：`PATCHED` 打上 / `ALREADY` 跳过 / `UPSTREAM` 上游已原生实现则自动退役 / `DRIFT` 锚点没了停手报错（见 README「用法」）。

## P1 · 借 dsh-meme 的表情库（只读取图桥）（`--only meme`，22 处 + 1 个新文件）

这一组的改动**不放在 `*-hunks.json` 里**，直接写在 `patch-fish-soul.mjs` 的 `patchMeme()` 内（`replaceOnce` / `replaceFunction`），下面按脚本源码逐处列出。

| # | 目标文件 | 改了什么 | 类型 |
| --- | --- | --- | --- |
| 0 | `lib/meme-bridge.js` | 新增只读取图桥（内容来自 `assets/meme-bridge.js`，已存在且一致则跳过） | 新文件 |
| 1 | `stickers.js` | 加 imageRef 帮助函数 | 锚点替换 |
| 2 | `stickers.js` | stickerConfig 加 meme 开关 | 锚点替换 |
| 3 | `stickers.js` | StickerBox 构造参数加 meme | 锚点替换 |
| 4 | `stickers.js` | 整函数替换 `async resolveFeelRefs(` | 整函数替换 |
| 5 | `stickers.js` | 整函数替换 `async pickByFeel(` | 整函数替换 |
| 6 | `gateway.js` | 挑表情日志改成友好名字 | 锚点替换 |
| 7 | `index.js` | import { createMemeBridge } | 锚点替换 |
| 8 | `index.js` | 造 meme 桥 | 锚点替换 |
| 9 | `index.js` | 把 meme 桥交给 StickerBox | 锚点替换 |
| 10 | `index.js` | 提示词里加借库说明 | 锚点替换 |
| 11 | `config-schema.js` | config-schema 加 meme | 锚点替换 |
| 12 | `routes-v07.js` | 把开关从 QQ 页搬走 | 锚点替换 |
| 13 | `client.js` | 搬到「日常 → 表情包」页了 | 锚点替换 |
| 14 | `client.soul.js` | 表情包页读 meme 状态 | 锚点替换 |
| 15 | `client.soul.js` | 表情包配置看 dsh-meme 设置 | 锚点替换 |
| 16 | `stickers.js` | 没写要什么表情 | 锚点替换 |
| 17 | `gateway.js` | 抖音私信带图 / 带会话 ID | 锚点替换 |
| 18 | `gateway.js` | 抖音私信签名加图 | 锚点替换 |
| 19 | `gateway.js` | 抖音私信拼上图片段 | 锚点替换 |
| 20 | `gateway.js` | 抖音私信传会话 ID | 锚点替换 |
| 21 | `gateway.js` | 抖音分支带上图片 | 锚点替换 |
| 22 | `douyin-social.js` | /\\[表情\\s*[:：]/.test(out.text) | 锚点替换 |

涉及文件：`stickers.js` / `gateway.js` / `index.js` / `config-schema.js` / `routes-v07.js` / `client.js` / `client.soul.js` / `douyin-social.js`。

| 项 | 说明 |
| --- | --- |
| 开关 | 设置 → 表情包 → 「用 dsh-meme 的表情库」（默认关） |
| 上游状态 | 🟡 仍需（上游未接入 dsh-meme）；上游 lib 下任意 js 出现 `dshMeme` 就在运行时自动退役 |
| 标记 | 每处改动行尾带 `FS-MEME-BRIDGE-PATCH`，`--check` 与体检靠它认 |
| 关闭方式 | 关掉开关即可；彻底回滚就删 `lib/meme-bridge.js` 并把 `lib/` 从备份拷回 |

## P2 · douyin-social —— 回评论发不出 / 图文无 BGM（`--only douyin`，6 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `douyin-comment-visible` | `lib/douyin-social.js` | 评论区状态按可见性判定（折叠态不再误判为已打开） | `itemsVisible` |
| 2 | `douyin-note-tab` | `lib/douyin-social.js` | 作品详情页只走 note/video 直链 + 点右侧「评论(n)」Tab | — |
| 3 | `douyin-note-tab-click` | `lib/douyin-social.js` | note 页先点右侧「评论(n)」Tab 再找评论图标 | — |
| 4 | `douyin-reply-visible` | `lib/douyin-social.js` | 回复只在可见评论条目里找并用真实鼠标点击 | `const pool = shown.length ? shown : all;` |
| 5 | `douyin-music-trace` | `lib/douyin-social.js` | BGM 挑歌先滤掉非歌曲条目（0.15.32：配乐不确认就不发布，不再硬兜底） | `douyin.music.last` |
| 6 | `douyin-social-header` | `lib/douyin-social.js` | douyin-social.js 文件头加补丁标记 | `__never_by_upstream_social_header__` |

<details><summary>锚点原文（marker）</summary>

```text
# douyin-comment-visible
const boxes = [...document.querySelectorAll

# douyin-note-tab
评论[（(]?

# douyin-note-tab-click
const tab = await br.eval(

# douyin-reply-visible
const shown = all.filter(vis);

# douyin-music-trace
创作的原声

# douyin-social-header
FS-DOUYIN-SOCIAL-PATCH

```

</details>

## P3 · index —— 热更新后人格卡 + 记忆块掉线（`--only remount`，3 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `index-remount-our-session` | `lib/index.js` | 自家会话每条消息补挂人格段（热更新后人格卡 + 记忆块不再掉线） | `mountSectionsFor(payload?.agent);` |
| 2 | `index-remount-map` | `lib/index.js` | sectionsMounted 从 Set 改 Map（换 ctx 才重挂，同一 ctx 不重复注册） | `sectionsMounted.get(id) === agent.ctx` |
| 3 | `index-remount-set` | `lib/index.js` | sectionsMounted 换成 Map 后，登记改成 set(id, ctx)（原来 Set 的 add 在 Map 上会 TypeError） | — |

<details><summary>锚点原文（marker）</summary>

```text
# index-remount-our-session
if (gateway?.isOurSession(agentId) === true) mountSectionsFor(payload?.agent);

# index-remount-map
const sectionsMounted = new Map();

# index-remount-set
sectionsMounted.set(id, agent.ctx);

```

</details>

## P4 · 设置 → 系统 → 已装插件（`--only plugins`，5 处）

另有整文件模块：`assets/plugins-route.js` → 插件 `lib/`（channels.wechat.js 落到 lib/channels/；内容变了要同步升脚本里的版本戳，见维护约定）。

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `client-system-plugins-tab` | `lib/client.js` | 系统设置多一个「个人插件」子页 | `["plugins", "个人插件"]` |
| 2 | `client-installed-plugins-pane` | `lib/client.js` | 个人插件（dsh-fish-soul 补丁）清单 | `function InstalledPlugins()` |
| 3 | `client-plugins-pane-route` | `lib/client.js` | 面板分发里把「个人插件」子页接到清单组件 | `subtab === "plugins" ? h(Boundary, { name: "已装插件" }` |
| 4 | `routes-import-plugins` | `lib/routes.js` | routes.js 引入 plugins 路由 | `handlePluginsRoute` |
| 5 | `routes-mount-plugins` | `lib/routes.js` | 路由分派里挂上 /plugins/* | `handlePluginsRoute({ method, path, req, send, sameOrigin })` |

<details><summary>锚点原文（marker）</summary>

```text
# client-system-plugins-tab
["plugins", "个人插件"]

# client-installed-plugins-pane
function InstalledPlugins()

# client-plugins-pane-route
subtab === "plugins" ? h(Boundary, { name: "已装插件" }

# routes-import-plugins
import { handlePluginsRoute } from './routes-plugins.js';

# routes-mount-plugins
if (await handlePluginsRoute({ method, path, req, send, sameOrigin })) return;

```

</details>

## P5 · 抖音 —— 主动给互关好友发私信（`--only dm`，25 处）

另有整文件模块：`assets/douyin-proactive.js` → 插件 `lib/`（channels.wechat.js 落到 lib/channels/；内容变了要同步升脚本里的版本戳，见维护约定）。

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `dm-social-import` | `douyin-social.js` | import 主动私信模块 | — |
| 2 | `dm-social-methods` | `douyin-social.js` | 加 maybeDm / dmNow / dmCandidates，status 带 dm | — |
| 3 | `dm-index-tick` | `index.js` | 自走层 tick 里问一次要不要主动发 | — |
| 4 | `dm-persona-soul` | `index.js` | 抖音主动私信：把人格卡全文递给 DouyinSocial | — |
| 5 | `dm-schema` | `config-platforms.js` | config-platforms.js：配置 schema 加 dm（同一个人一天几次 / 同一个人隔几小时 / 选中的名单） | — |
| 6 | `dm-state` | `routes-douyin.js` | 设置页状态回显 dm（含候选名单与已选人） | — |
| 7 | `dm-save` | `routes-douyin.js` | 保存设置带 dm（含 targets 校验） | — |
| 8 | `dm-now-route` | `routes-douyin.js` | 新路由 /douyin/dm-candidates 与 /douyin/dm-now | — |
| 9 | `dm-form` | `client.douyin.js` | 表单初值加 dmPerDay/dmCoolHours | — |
| 10 | `dm-vars` | `client.douyin.js` | 取出 dm 状态 + 勾选名单的本地状态 | — |
| 11 | `dm-saveui` | `client.douyin.js` | 保存时带上 dm（含 targets） | — |
| 12 | `dm-ui` | `client.douyin.js` | 设置页加「主动私信」分组（拉名单 / 点选人 / 一天几次 / 隔几小时） | — |
| 13 | `dm-http-client` | `lib/douyin-http.js` | 纯 HTTP 客户端补 selfProfile / collection / userPosts（分享视频按类型挑作品要用） | `__never_by_upstream_dm_http_client__` |
| 14 | `dm-http-social` | `lib/douyin-social.js` | DouyinSocial 接纯 HTTP 客户端（分享视频按类型挑作品） | `__never_by_upstream_dm_http_social__` |
| 15 | `dm-http-index` | `lib/index.js` | 实例化 DouyinSocial 时传入 douyinHttp | `__never_by_upstream_dm_http_index__` |
| 16 | `gw-dm-session-methods` | `lib/gateway.js` | gateway：加 triggerDouyinProactive（主动私信走会话，发送交给上游 sendDouyin） | — |
| 17 | `gw-dm-session-reply` | `lib/gateway.js` | sendReply：主动私信那一轮允许回抖音（forceDouyin） | — |
| 18 | `gw-dm-session-silent` | `lib/gateway.js` | sendReply：她这轮不说话时回置 douyinSilent | — |
| 19 | `gw-dm-session-quiet` | `lib/gateway.js` | sendReply：她只发了表情没说话时，主动私信那轮记成静默 | — |
| 20 | `gw-dm-session-send` | `lib/gateway.js` | sendReply：抖音分支把「发出去没」记到 st（主动私信要判断） | — |
| 21 | `dm-session-social-field` | `lib/douyin-social.js` | DouyinSocial 记住 sayViaSession（没接上就退回插件自己发） | — |
| 22 | `dm-session-wire` | `lib/index.js` | index.js 把 gateway.triggerDouyinProactive 接到 DouyinSocial.sayViaSession | — |
| 23 | `gw-dm-say-silent` | `lib/gateway.js` | gateway：这轮没有任何文字产出（也没图）时置 douyinSilent 并记一条 silent，堵住无痕吞字 | — |
| 24 | `gw-dm-trace-life` | `lib/gateway.js` | sendReply：抖音会话发出去的私信也记一条 recent（source=life） | — |
| 25 | `dm-ui-src` | `client.douyin.js` | 设置页「最近发过」每条标出来源（srcLabel） | — |

<details><summary>锚点原文（marker）</summary>

```text
# dm-social-import
FS-DM-import

# dm-social-methods
FS-DM-methods

# dm-index-tick
FS-DM-tick

# dm-persona-soul
FS-DM-persona

# dm-schema
FS-DM-schema

# dm-state
FS-DM-state

# dm-save
FS-DM-save

# dm-now-route
FS-DM-now

# dm-form
FS-DM-form

# dm-vars
FS-DM-var

# dm-saveui
FS-DM-saveui

# dm-ui
FS-DM-ui

# dm-http-client
async userPosts(secUid

# dm-http-social
this.http = http ?? null

# dm-http-index
分享视频时按类型挑作品：走纯 HTTP 拿她自己的作品列表

# gw-dm-session-methods
[FS-DM-SESSION]

# gw-dm-session-reply
const forceDouyin = platformOf(st?.channelId)

# gw-dm-session-silent
douyinOutbound

# gw-dm-session-quiet
if (st.douyinOutbound === true) st.douyinSilent = true;
			return true;
		}
		const platform

# gw-dm-session-send
st.douyinSent = ok && delivered === true

# dm-session-social-field
this.sayViaSession = typeof sayViaSession

# dm-session-wire
sayViaSession: (name, hint) =>

# gw-dm-say-silent
这轮没有任何文字产出

# gw-dm-trace-life
FS-DM-TRACE-LIFE

# dm-ui-src
FS-DM-SOURCE

```

</details>

## P6 · 刷到有意思的就发给你 → 视频卡片（`--only share`，9 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `share-social-import` | `lib/douyin-social.js` | douyin-social.js：引入 shareBrowsedVideo（刷到的视频也发卡片） | `share.intent.` |
| 2 | `share-social-method` | `lib/douyin-social.js` | douyin-social.js：加 dmShareBrowsed（把刷到的视频用卡片发给主人） | `share.intent.` |
| 3 | `share-index-target` | `lib/index.js` | index.js：抖音刷到的分享改发抖音私信卡片（douyinShareTarget + douyinShareCard） | `share.intent.` |
| 4 | `share-life-dep` | `lib/life.js` | life.js：LifeEngine 接 douyinShareCard（发视频卡片） | `share.intent.` |
| 5 | `share-life-queuesig` | `lib/life.js` | life.js：queueShare 收下 videoId（刷到的那条视频） | `share.intent.` |
| 6 | `share-life-reason` | `lib/life.js` | life.js：抖音刷到的分享存成卡片信息（不再存「链接 + 感受」那句） | `share.intent.` |
| 7 | `share-life-parse` | `lib/life.js` | life.js：加 parseShareCard（认 reason 里存的卡片信息，顺手拼出退回用的链接文案） | `share.intent.` |
| 8 | `share-life-deliver` | `lib/life.js` | life.js：deliverOne 先发视频卡片，卡片不通才退回发链接（QQ） | `share.intent.` |
| 9 | `share-browse-videoid` | `lib/douyin-browse.js` | douyin-browse.js：把刷到的那条视频的 id 一起交上去（发卡片要用） | `share.intent.` |

<details><summary>锚点原文（marker）</summary>

```text
# share-social-import
[FS-SHARE-CARD] 引入 shareBrowsedVideo

# share-social-method
dmShareBrowsed(opts)

# share-index-target
[FS-SHARE-CARD] 刷到的分享改发抖音私信卡片

# share-life-dep
this.douyinShareCard =

# share-life-queuesig
queueShare({ platform, title, author, url, impression, videoId })

# share-life-reason
SHARE_CARD_TAG]${JSON.stringify

# share-life-parse
function parseShareCard(

# share-life-deliver
[FS-SHARE-CARD] 刷到的分享先发视频卡片

# share-browse-videoid
afterRound(this, '抖音', watched, (w) => ({ title: w.title, author: w.author, videoId: w.id }))

```

</details>

## P7 · 微信（WechatAgent）↔ 人格记忆互通（`--only wechat`，26 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `W01` | `lib/chat-archive.js` | 聊天存档：通道归一化（wechat:private / wechat:group）+ 外部桥接写入 append / recent 读取 | — |
| 2 | `W02` | `lib/chat-archive.js` | 聊天存档：取样 sample() 也按归一化通道查 | — |
| 3 | `W03` | `lib/db.js` | db：新增 person_wechat_alias 表（微信 id → canonical_id），person 表结构不动 | — |
| 4 | `W04` | `lib/db.js` | db：老库启动时补建微信别名表 + 唯一索引 | — |
| 5 | `W05` | `lib/db.js` | db：微信认人（canonicalOfWechat / findPersonByWechat / setWechatAlias / resolveOrCreateWechatPerson） | — |
| 6 | `W06` | `lib/gateway-util.js` | gateway-util：微信通道判定（wechatKindOf / isWechatChannelId），platformOf 认出 wechat | — |
| 7 | `W07` | `lib/gateway-util.js` | gateway-util：通道种类识别加微信（wechat-private / wechat-group） | — |
| 8 | `W08` | `lib/gateway-util.js` | gateway-util：微信私聊 / 微信群的中文名、群聊判定、群主归一口径 | — |
| 9 | `W09` | `lib/gateway.js` | gateway：微信私聊 / 微信群不并进 QQ 会话（两侧通道各自独立，只共享人格与记忆） | — |
| 10 | `W10` | `lib/index.js` | index.js：引入微信认人 API | — |
| 11 | `W11` | `lib/index.js` | index.js：微信通道取人 / 群 id（兼容 wechat-private: 老写法） | — |
| 12 | `W12` | `lib/index.js` | index.js：插件重启重建会话时按平台认人（微信走别名表，不再当 QQ 号查） | — |
| 13 | `W13` | `lib/index.js` | index.js：入站消息按微信渠道认人（没登记就建 person + 补登记别名） | — |
| 14 | `W14` | `lib/life.js` | life：主动开口的冷却 / 配额把微信算独立平台 | — |
| 15 | `W15` | `lib/routes-soul.js` | 聊天存档接口：新增 /chat-archive/recent 与 /chat-archive/append，白名单放行微信通道 | — |
| 16 | `W16` | `lib/slang.js` | slang：引入微信 / QQ 认人 API | — |
| 17 | `W17` | `lib/slang.js` | slang：私聊跨渠道共桶（同一个人的微信私聊与 QQ 私聊共用黑话 / 表达） | — |
| 18 | `W18` | `lib/slang.js` | slang：读取时按共桶取，取不到再回退原通道键 | — |
| 19 | `W19` | `lib/slang.js` | slang：学到的东西写进共桶 | — |
| 20 | `W20` | `lib/slang.js` | slang：手动合并写进共桶 | — |
| 21 | `W21` | `lib/slang.js` | slang：外部导入写进共桶 | — |
| 22 | `W22` | `lib/soul-memory.js` | soul-memory：记忆卡片 / 联系人清单的通道种类认得出微信（wechat-private / wechat-group，不再记成 qq-private） | — |
| 23 | `W23` | `lib/gateway.js` | 微信出站表情挑选结果落日志（[表情:] 到底挑到没挑到，对着日志能看见） | — |
| 24 | `W24` | `lib/index.js` | 微信回复规则变量（replyIsWechat） | — |
| 25 | `W25` | `lib/index.js` | 微信回复规则整段（分条 / [表情:] 走 dsh-meme 图库 / 防被带跑 / 上网） | — |
| 26 | `W26` | `lib/gateway.js` | 微信出站不再丢段：一轮里多条 assistant/message 按 id 累积（以前是覆盖，只剩最后一条） | — |

<details><summary>锚点原文（marker）</summary>

```text
# W01
export function normalizeArchiveChannel

# W02
const rows = ch !== ''

# W03
-- 微信身份映射（第一阶段）：照 person_qq_alias 的样子单独一张表

# W04
老库靠这里补表

# W05
export function resolveOrCreateWechatPerson

# W06
export function wechatKindOf

# W07
wechatKindOf(channelId) === 'group' ? 'wechat-group' : 'wechat-private'

# W08
if (kind === 'wechat-private') return '微信私聊';

# W09
if (platformOf(chat?.channelId) === 'wechat') return chat;

# W10
resolveOrCreateBiliPerson, resolveOrCreateWechatPerson,

# W11
function wechatIdOfChannel(channelId) {

# W12
const personId = platform === 'wechat' ? wechatIdOfChannel(row.channel_id) : id;

# W13
if (platformOf(m?.channelId) === 'wechat') {

# W14
if (s.startsWith('wechat:') || s.startsWith('wechat-private:') || s.startsWith('wechat-group:')) return 'wechat';

# W15
if(path === '/chat-archive/recent' && method === 'GET') {

# W16
import { getKv, setKv, canonicalOfWechat, findPersonByQq } from './db.js';

# W17
export function slangBucket(db, channelId) {

# W18
const bucket = slangBucket(this.db, channelId);

# W19
setKv(this.db, `slang.${slangBucket(this.db, channelId)}`, { ...d, terms: terms.slice(0, MAX_TERMS)

# W20
setKv(this.db, `slang.${slangBucket(this.db, channelId)}`, d);
		return d;

# W21
setKv(this.db, `slang.${slangBucket(this.db, channelId)}`, d);
		return { terms: addedTerms, expressions: addedExpr, skipped };

# W22
const isWechat = channelId.startsWith('wechat:')

# W23
[FS-WECHAT-STICKER-TRACE]

# W24
const replyIsWechat = replyWhere === 'wechat-private' || replyWhere === 'wechat-group';

# W25
if (replyIsWechat) {

# W26
[FS-WECHAT-SEG-LOST]

```

</details>

## P8 · 平台 → 微信设置页 + 表情只发动图（`--only wechat-pane`，28 处）

另有整文件模块：`assets/client.wechat.js` → 插件 `lib/`（channels.wechat.js 落到 lib/channels/；内容变了要同步升脚本里的版本戳，见维护约定）。

判定口径：`client.wechat.js` 落地后还会被别的组（群设定那两处）继续打锚点，所以 `--check` 不拿模板逐字比，而是把仓库里所有以它为目标的重放到模板上，再与安装文件比对 —— 一致判 `ALREADY`，不一致按 `DRIFT` 真实计入汇总。

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `W27` | `lib/config-schema.js` | config-schema：新增 wechat 配置块（含表情动图两项） | — |
| 2 | `W28` | `lib/gateway.js` | gateway：新增 wechatStickerPrefs()（读微信表情动图偏好） | — |
| 3 | `W29` | `lib/gateway.js` | gateway：微信出站按描述挑表情时透传动图偏好 | — |
| 4 | `W30` | `lib/gateway.js` | gateway：微信出站按感觉挑表情时也透传动图偏好 | — |
| 5 | `W31` | `lib/stickers.js` | stickers：resolveFeelRefs 收 animatedFirst / animatedStrict | — |
| 6 | `W32` | `lib/stickers.js` | stickers：resolveFeelRefs 把动图偏好传给 pickByFeel | — |
| 7 | `W33` | `lib/stickers.js` | stickers：pickByFeel 收 animatedFirst / animatedStrict | — |
| 8 | `W34` | `lib/stickers.js` | stickers：pickByFeel 动图排前面 + 严格模式挑不到就不发 | — |
| 9 | `W35` | `lib/stickers.js` | stickers：resolveMemeTags 收 animatedFirst / animatedStrict | — |
| 10 | `W36` | `lib/stickers.js` | stickers：resolveMemeTags 按描述挑图时带上动图偏好 | — |
| 11 | `W37` | `lib/stickers.js` | stickers：pickFromMeme 借 dsh-meme 时也先挑 GIF | — |
| 12 | `W38` | `lib/stickers.js` | stickers：挑图结果带 animated 标记 | — |
| 13 | `W40` | `lib/meme-bridge.js` | meme-bridge：加 isGif / usable 判定 | — |
| 14 | `W42` | `lib/meme-bridge.js` | meme-bridge：返回 animated 标记 | — |
| 15 | `W43` | `lib/routes.js` | routes：新增 wechatState()（微信配置回显） | — |
| 16 | `W44` | `lib/routes.js` | /channels/state 回显里加 wechat | — |
| 17 | `W45` | `lib/routes.js` | routes：新增 POST /channels/wechat-config（只存 soul 侧微信设置） | — |
| 18 | `W46` | `lib/client.js` | client：页签短名与子页签加「微信」 | — |
| 19 | `W46b` | `lib/client.js` | 平台页签里加「微信」 | — |
| 20 | `W47` | `lib/client.js` | client：微信子页签也走 channels 轮询 | — |
| 21 | `W48` | `lib/client.js` | client：微信子页签渲染 WechatPane | — |
| 22 | `W49` | `lib/stickers.js` | stickers：微信要动图时直接借 dsh-meme 图库（不再先挑本地收藏） | — |
| 23 | `W50` | `lib/stickers.js` | stickers：加 stageMemeGif（图库 gif 落一份到 _stickers） | — |
| 24 | `W51` | `lib/stickers.js` | stickers：面板清单忽略 meme-*.gif | — |
| 25 | `wechat-pane-moments-fields` | `lib/routes.js` | 微信设置页 —— /channels/wechat-config 接受朋友圈 / 群点名 / 出站换图三个新字段 | — |
| 26 | `W52` | `lib/routes.js` | routes：新增 GET /channels/wechat-groups（微信设置页群名单可视化） | — |
| 27 | `wechat-pane-parity-schema` | `lib/config-schema.js` | 微信配置项补 allFriends / mentionOnly / stickerOutboundSwap（以前存进 JSON 会被 schema 剥掉） | — |
| 28 | `wechat-pane-parity-state` | `lib/routes.js` | 微信设置页状态回显 allFriends / mentionOnly / stickerOutboundSwap（以前永远显示关） | — |

<details><summary>锚点原文（marker）</summary>

```text
# W27
stickerAnimatedStrict: z.boolean().default(false), // 挑不到动图就不发这张（宁可没有也不发静态）

# W28
/** 微信表情偏好：微信只认 GIF 动图，静态图发过去一定不动（平台 → 微信 → 表情）[FS-WECHAT-PANE] */

# W29
const tagged = await this.stickers?.resolveMemeTags(feelText, row.workspace_path, this.embedder, { model: this.embeddingModel(), ...stickerPrefs })

# W30
const r = await this.stickers?.resolveFeelRefs(feelText, row.workspace_path, this.embedder, { model: this.embeddingModel(), ...stickerPrefs }) ?? { text: feelText, resolved: [] };

# W31
async resolveFeelRefs(text, workspacePath, embedder, { model = '', animatedFirst = false, animatedStrict = false } = {}) {

# W32
const r = await this.pickByFeel(workspacePath, one.feel, embedder, { model, top: 5, animatedFirst, animatedStrict });

# W33
async pickByFeel(workspacePath, feel, embedder, { model = '', avoid = [], top = 5, animatedFirst = false, animatedStrict = false } = {}) {

# W34
const ordered = wantAnim ? [...ranked].sort((a, b) => (isGif(b.file) ? 1 : 0) - (isGif(a.file) ? 1 : 0)) : ranked;

# W35
async resolveMemeTags(text, workspacePath, embedder, { model = '', max = 2, animatedFirst = false, animatedStrict = false } = {}) {

# W36
resolved.push({ desc, file: r.ok ? r.file : null, fromMeme: r.fromMeme === true, animated: r.animated === true, reason: r.ok ? null : (r.reason ?? null) });

# W37
async pickFromMeme(feel, avoid = [], { animatedFirst = false, animatedStrict = false } = {}) {

# W38
animated: r.animated === true,

# W40
const isGif = (p) => extname(String(p ?? '')).toLowerCase() === '.gif';

# W42
animated: isGif(hit.path),

# W43
const list = (v) => (Array.isArray(v) ? v.map((x) => String(x)).filter(Boolean) : []);

# W44
wechat: wechatState(),

# W45
const list = (v, fallback) => (v === undefined ? (Array.isArray(fallback) ? fallback : []) : (Array.isArray(v) ? v : []).map((x) => String(x).trim()).filter(Boolean));

# W46
const TAB_KEYS = { memory: "忆", character: "角", daily: "常", channels: "台", models: "模", system: "统", guide: "引", retrieval: "索", persona: "人", life: "自", inspector: "忆", activity: "动", behavior: "习", qq: "Q", bili: "B", douyin: "抖", wechat: "微", version: "版", diag: "志" };

# W46b
["wechat", "微信"]

# W47
const fn = subtab === "retrieval" ? loadRetrieval : subtab === "qq" || subtab === "bili" || subtab === "douyin" || subtab === "wechat" ? loadChannels : null;

# W48
: subtab === "wechat" ? h(ChunkTab, { file: "client.wechat.js", pick: (m) => m.WechatPane, failText: "微信页加载失败", data: channels, refresh: loadChannels, notify })

# W49
// [FS-WECHAT-STICKER-ONLYMEME] 要动图（微信）时一律直接去 dsh-meme 图库挑真 GIF，不再先挑本地收藏：

# W50
stageMemeGif(workspacePath, absPath) {

# W51
if (/^meme-[0-9a-f]{6,}\.gif$/i.test(name)) continue;

# wechat-pane-moments-fields
FS-WECHAT-PANE-2

# W52
// ── 微信群名单（设置页「群里怎么接话」的可视化数据源）──

# wechat-pane-parity-schema
// [FS-WECHAT-PARITY] 私聊白名单：空 = 谁都不放行（想全放开请打开 allFriends）；主人不受这份名单限制

# wechat-pane-parity-state
// [FS-WECHAT-PARITY] 这三项以前不回显：面板上「所有私聊都回」「只在叫名字时才回」「出站换动图」永远是关

```

</details>

## P9 · 微信运输层 —— 出站通道 / 入站口 / 网关挂载（`--only wechat-transport`，24 处）

另有整文件模块：`assets/wechat-inbound.js` / `assets/channels.wechat.js` → 插件 `lib/`（channels.wechat.js 落到 lib/channels/；内容变了要同步升脚本里的版本戳，见维护约定）。

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-transport-gateway-01` | `lib/gateway.js` | ChatGateway 构造参数加 wechat 通道 | — |
| 2 | `wechat-transport-gateway-02` | `lib/gateway.js` | this.wechat 存下微信通道 | — |
| 3 | `wechat-transport-gateway-03` | `lib/gateway.js` | Outbox 选通道：声明 self 并按 channel_id 取通道 | — |
| 4 | `wechat-transport-gateway-04` | `lib/gateway.js` | Outbox 通道 shim：connected / send 走 channelFor | — |
| 5 | `wechat-transport-gateway-05` | `lib/gateway.js` | allSessions 带上微信会话 | — |
| 6 | `wechat-transport-gateway-06` | `lib/gateway.js` | wechatConfig / channelFor / isMasterOf / trackMasterActivity 四个微信方法 | — |
| 7 | `wechat-transport-gateway-07` | `lib/gateway.js` | chatTitle 微信分支（微信·昵称（主人） / 微信群·群名） | — |
| 8 | `wechat-transport-gateway-08` | `lib/gateway.js` | onWechatMessage + wechatToMessage 微信入站方法 | — |
| 9 | `wechat-transport-gateway-09` | `lib/gateway.js` | decide：主人活跃时间改走 trackMasterActivity | — |
| 10 | `wechat-transport-gateway-10` | `lib/gateway.js` | decide：好友判定微信走白名单 | — |
| 11 | `wechat-transport-gateway-11` | `lib/gateway.js` | decide：memorize 标题带微信前缀 | — |
| 12 | `wechat-transport-gateway-12` | `lib/gateway.js` | handleCommand：回复（第一处）走 channelFor | — |
| 13 | `wechat-transport-gateway-13` | `lib/gateway.js` | handleCommand：回复（第二处）走 channelFor | — |
| 14 | `wechat-transport-gateway-14` | `lib/gateway.js` | 出站 sendReply 走 channelFor（微信必须） | — |
| 15 | `wechat-transport-index-01` | `lib/index.js` | index 引入 WechatChannel / WechatInboundServer | — |
| 16 | `wechat-transport-index-02` | `lib/index.js` | index 加 wechatCfg() | — |
| 17 | `wechat-transport-index-03` | `lib/index.js` | index 加 wechatChannel / wechatInbound 变量 | — |
| 18 | `wechat-transport-index-04` | `lib/index.js` | index 建 WechatChannel 实例 | — |
| 19 | `wechat-transport-index-05` | `lib/index.js` | index 把 wechat 通道注入 ChatGateway 参数 | — |
| 20 | `wechat-transport-index-06` | `lib/index.js` | index 启动微信通道 + 入站服务 + 卸载清理 | — |
| 21 | `wechat-transport-gateway-15` | `lib/gateway.js` | 语音段带上原文：微信语音网关（WhaleLauncher 桥）要靠它合成 | — |
| 22 | `wechat-transport-gateway-16` | `lib/gateway.js` | 私聊放行：主人按平台认（微信用 masterUserIds，QQ 才用 masterQqUin） | — |
| 23 | `wechat-transport-gateway-18` | `lib/gateway.js` | 语音保存许可：微信私聊不再拿 QQ 主人号 / QQ 通道比对 | — |
| 24 | `wechat-transport-gateway-19` | `lib/gateway.js` | 群里插话打分：「主人」也按平台认（微信里主人不再被当路人） | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-transport-gateway-01
constructor({ ctx, db, clock, getConfig, log, channel, wechat = null, bili = null, browser = null, douyin = null, douyinBrowser = null, canvasConvert = null, soul, voice = null, stickers = null, slang = null, agentSections = null, groupAdmin = null, embedder = null, embeddingCfg = null, diag = null }) {

# wechat-transport-gateway-02
this.channel = channel;
		/** v1.x：微信通道（出站打给 WechatAgent 的 social-bridge；入站见 wechat-inbound.js）[FS-WECHAT-TRANSPORT] */
		this.wechat = wechat;
		this.bili = bili;

# wechat-transport-gateway-03
/** v0.11.1：QQ 没发出去的回复排队重发（落在 soul.db，重启也不丢） */
		// [FS-WECHAT-TRANSPORT] 重发也要按 channel_id 选通道：微信的回复不能被当成 QQ 重发
		const self = this;
		this.outbox = new Outbox({

# wechat-transport-gateway-04
db, log: this.log,
			channel: {
				get connected() { return self.channel?.connected === true || self.wechat?.connected === true; },
				send: (channelId, segs, convId) => self.channelFor(channelId).send(channelId, segs, convId)
			},

# wechat-transport-gateway-05
return [...listChatSessions(this.db, 'qq'), ...listChatSessions(this.db, 'bili'), ...listChatSessions(this.db, 'douyin'), ...listChatSessions(this.db, 'wechat')];

# wechat-transport-gateway-06
interject: interjectConfig(q.interject)
		};
	}

	/** 微信的运行配置：结构与 qqConfig 对齐，判定 / 分批 / 接话那套逻辑两边共用。[FS-WECHAT-TRANSPORT] */
	wechatConfig() {
		const w = this.getConfig().wechat ?? {};
		const list = (v) => (Array.isArray(v) ? v.map((x) => String(x).trim()).filter(Boolean) : []);
		return {
			enabled: w.enabled === true,
			masterUserIds: list(w.masterUserIds),
			privateAllowList: list(w.privateAllowList),
			groupAllowList: list(w.groupAllowList),
			allGroups: w.allGroups !== false,
			followUpCount: Number.isFinite(Number(w.followUpCount)) ? Number(w.followUpCount) : 6,
			followUpSeconds: Number.isFinite(Number(w.followUpSeconds)) ? Number(w.followUpSeconds) : 180,
			followUpSmart: w.followUpSmart === true,
			batchMs: Number.isFinite(Number(w.batchMs)) ? Number(w.batchMs) : 800,
			replyWindowMinutes: Number.isFinite(Number(w.replyWindowMinutes)) ? Number(w.replyWindowMinutes) : 30,
			callNames: list(w.callNames),
			interject: interjectConfig(w.interject)
		};
	}

	/** channel_id → 该走哪个通道发 / 问：微信走 WechatChannel，其余走 SnowLuma。[FS-WECHAT-TRANSPORT] */
	channelFor(channelId) {
		if (platformOf(channelId) === 'wechat') {
			if (this.wechat === null) throw new Error('微信通道没起来');
			return this.wechat;
		}
		return this.channel;
	}

	/** 这条消息是不是主人发的（QQ 比 QQ 号，微信比白名单里的主人 id）。 */
	isMasterOf(m) {
		if (platformOf(m?.channelId) === 'wechat') return this.wechatConfig().masterUserIds.includes(String(m.userId ?? ''));
		return m?.userId === this.masterQq();
	}

	/** 主人最近一次跟她说话的时间（QQ 主人号 + 微信主人）。 */
	trackMasterActivity(m) {
		if (!this.isMasterOf(m)) return;
		const at = Number(m.timeMs);
		if (Number.isFinite(at) && at > 0) this.masterActiveAt = Math.max(this.masterActiveAt, at);
	}

# wechat-transport-gateway-07
async chatTitle(chat) {
		// [FS-WECHAT-TRANSPORT] 微信会话标题：微信·<昵称>（主人）/ 微信群·<群名>
		if (platformOf(chat.channelId) === 'wechat') {
			const isGroup = chat.chatType === 'group';
			const name = chat.title || chat.targetId;
			const master = !isGroup && this.wechatConfig().masterUserIds.includes(String(chat.targetId ?? ''));
			return `${isGroup ? '微信群' : '微信'}·${sanitizeName(name, chat.targetId)}${master ? '（主人）' : ''}`;
		}
		if (platformOf(chat.channelId) === 'douyin') {

# wechat-transport-gateway-08
* 微信入站（来自 wechat-inbound.js，由 WechatAgent 的 social-bridge 转发）。[FS-WECHAT-TRANSPORT]

# wechat-transport-gateway-09
this.trackMasterActivity(m); // [FS-WECHAT-TRANSPORT] QQ 主人号 + 微信主人，一并记
		if (!stale && this.isMasterOf(m) && await this.handleCommand(m)) return; // [FS-WECHAT-TRANSPORT]

# wechat-transport-gateway-10
// [FS-WECHAT-TRANSPORT] 微信没有"好友/临时会话"之分，一律看白名单（名单外的微信私聊只记不回）
			const friend = platformOf(m.channelId) === 'wechat'
				? this.channelFor(m.channelId).isFriend(m.userId)
				: (m.subType === 'friend' || this.channelFor(m.channelId).isFriend(m.userId) || this.isMasterOf(m));

# wechat-transport-gateway-11
this.note(paused && reason === '这个聊天暂停着' ? 'paused' : 'memorize', { channelId: m.channelId, who, text: m.text, reason, title: m.chatType === 'private' ? `${platformOf(m.channelId) === 'wechat' ? '微信' : 'QQ'}·${sanitizeName(who, m.userId)}` : '' });

# wechat-transport-gateway-12
try { await this.channelFor(m.channelId).send(m.channelId, [{ type: 'text', data: { text } }]); } catch { /* 发不出去也算生效 */ }

# wechat-transport-gateway-13
this.note('command', { channelId: m.channelId, who: m.nickname || '主人', text: m.text, reason: resume ? '恢复' : '暂停' });
		try { await this.channelFor(m.channelId).send(m.channelId, [{ type: 'text', data: { text } }]); } catch { /* 发不出去也算生效 */ }
		return true;

# wechat-transport-gateway-14
const id = await this.channelFor(row.channel_id).send(row.channel_id, segs, convId); // [FS-WECHAT-TRANSPORT]

# wechat-transport-index-01
import { DouyinHttp } from './douyin-http.js';
import { WechatChannel } from './channels/wechat.js'; // [FS-WECHAT-TRANSPORT]
import { WechatInboundServer } from './wechat-inbound.js'; // [FS-WECHAT-TRANSPORT]
import { fishSoulConfigSchema } from './config-schema.js';

# wechat-transport-index-02
const qqCfg = () => currentConfig.qq ?? {};
	/** 微信通道配置（见 fish-soul-config.json 的 wechat 段）[FS-WECHAT-TRANSPORT] */
	const wechatCfg = () => currentConfig.wechat ?? {};
	/** @type {ChatGateway|null} */

# wechat-transport-index-03
let groupAdmin = null;
	/** @type {GroupList|null} */
	let groupList = null;
	/** @type {WechatChannel|null} */
	let wechatChannel = null;
	/** @type {WechatInboundServer|null} */
	let wechatInbound = null;
	const channel = new SnowLumaChannel({

# wechat-transport-index-04
// [FS-WECHAT-TRANSPORT] 微信出站通道：入站由 wechat-inbound.js 的 HTTP 服务喂给 gateway
	wechatChannel = new WechatChannel({ getConfig: wechatCfg, log });
	gateway = new ChatGateway({

# wechat-transport-index-05
ctx, db, clock, getConfig, log, channel, wechat: wechatChannel, bili, browser, douyin, douyinBrowser, canvasConvert, voice, stickers, slang,

# wechat-transport-index-06
ctx.effect(() => () => channel.stop(), 'dsh-fish-soul: qq channel');
	// [FS-WECHAT-TRANSPORT] 微信：social-bridge 把消息 POST 进来（只有 wechat.enabled 才起，端口只绑回环）
	if (wechatCfg().enabled === true) {
		wechatChannel.start();
		wechatInbound = new WechatInboundServer({
			getConfig: wechatCfg,
			log,
			onMessage: (payload) => gateway.onWechatMessage(payload)
		});
		wechatInbound.start();
	}
	ctx.effect(() => () => { wechatInbound?.stop(); wechatChannel?.stop(); }, 'dsh-fish-soul: wechat channel');
	if (biliCfg().enabled === true) bili.start();

# wechat-transport-gateway-15
if (bytes) voiced[i] = { type: 'record', data: { file: `base64://${bytes.toString('base64')}`, text: paragraphs[i] } }; // [FS-WECHAT-VOICE] 带原文，供微信语音网关合成

# wechat-transport-gateway-16
// [FS-WECHAT-MASTER-PLATFORM] 主人放行按平台取：微信用 wechat.masterUserIds 命中，QQ 才用 masterQqUin

# wechat-transport-gateway-18
// [FS-WECHAT-VOICE-SAVE] 微信私聊以前拿 QQ 主人号和 QQ 通道比，永远判不成好友 → 语音从不落盘

# wechat-transport-gateway-19
// [FS-WECHAT-MASTER-PLATFORM] 插话打分里的「主人」也按平台认，不然微信里主人不算主人

```

</details>

## P10 · 微信 —— 主人接管开关 + 静态表情换动图 + 面板状态（`--only wechat-master`，11 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-master-01` | `lib/config-schema.js` | 微信配置：主人私聊接管开关要能存住（否则面板上开了保存完就回落） | — |
| 2 | `wechat-master-02` | `lib/config-schema.js` | 微信插话：让着你（masterQuiet）要能存住 | — |
| 3 | `wechat-master-03` | `lib/gateway.js` | 微信运行配置里带上 masterTakeover | — |
| 4 | `wechat-master-04` | `lib/gateway.js` | 主人私聊接管关掉时整条不进 soul（不回复、不记记忆） | — |
| 5 | `wechat-master-05` | `lib/gateway.js` | 微信出站：任何静态图（含 dsh-meme 缓存的 webp）发之前先换成真动图 | — |
| 6 | `wechat-master-06` | `lib/gateway-media.js` | 新增 wechatAnimatedSwap：拿文件名当"感觉"去图库换一张真 GIF | — |
| 7 | `wechat-master-07` | `lib/routes.js` | /state 里算出「微信·嘉新（主人）」这条会话通到哪儿（认人、工作区、活跃） | — |
| 8 | `wechat-master-08` | `lib/routes.js` | 微信表情体检：借库开没开、图库有没有 GIF、上一次挑图结果 | — |
| 9 | `wechat-master-09` | `lib/routes.js` | /state 回给面板：接管开关 + 主人会话状态 | — |
| 10 | `wechat-master-10` | `lib/routes.js` | /state 回给面板：表情体检结果 | — |
| 11 | `wechat-master-11` | `lib/routes.js` | 保存微信配置时接受 masterTakeover | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-master-01
masterTakeover: z.boolean().default(true)

# wechat-master-02
masterQuietMinutes: z.number().default(5)

# wechat-master-03
masterTakeover: w.masterTakeover !== false

# wechat-master-04
master-takeover=off 丢弃主人私聊

# wechat-master-05
[FS-WECHAT-STICKER-ANIM] 微信只认 GIF

# wechat-master-06
async wechatAnimatedSwap(filePath, prefs = {}) {

# wechat-master-07
const wechatMasterSession = (masterIds) => {

# wechat-master-08
const wechatStickerDiag = () => {

# wechat-master-09
masterSession: wechatMasterSession(list(w.masterUserIds)),

# wechat-master-10
sticker: wechatStickerDiag(),

# wechat-master-11
masterTakeover: body.masterTakeover === undefined

```

</details>

## P11 · 语气收着点 —— 少摆大道理，括号动作只当神态（`--only behavior-tone`，2 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `behavior-tone-softer` | `lib/behavior.js` | 提示词 [说话方式] —— 允许关心、语气软一点（但不肉麻不凑甜话） | — |
| 2 | `behavior-guard-master` | `lib/behavior.js` | 提示词新增 [护主] —— 有人阴阳嘉新就顶回去，但不提“主人”、不解释关系 | — |

<details><summary>锚点原文（marker）</summary>

```text
# behavior-tone-softer
但关心要说出来

# behavior-guard-master
[护主] 谁拿嘉新阴阳

```

</details>

## P12 · 主动开口别交代来源 —— 去掉「刚看到个 / 听说」套话（`--only anti-template`，5 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `anti-template-no-source` | `lib/behavior.js` | 提示词新增 [别交代来源] —— 不许用“刚看到/刚刷到/刚发现”起头讲看到的事，也不交代消息来源 | — |
| 2 | `anti-template-proactive` | `lib/gateway.js` | 主动开口（QQ/微信/B站/桌面）—— 开头三条死规矩，禁“刚看到个/刚刷到”模板 | — |
| 3 | `anti-template-douyin-dm` | `lib/gateway.js` | 抖音私信跟话 —— 开头禁“刚看到/发了条/给你看个” | — |
| 4 | `anti-template-share` | `lib/life.js` | 分享由头 —— 措辞中性化，禁“刚刷到”起头、不交代来源 | — |
| 5 | `anti-template-social-regex` | `lib/social.js` | 套话检测正则扩容（上游已删除该检测 → 自动退役） | — |

<details><summary>锚点原文（marker）</summary>

```text
# anti-template-no-source
out.push('[别交代来源] 别用“刚看到、刚刷到、刚发现、刚听说、今天看

# anti-template-proactive
开头三条死规矩：第一句不许用「刚、刚刚、刚才、今天、最近」打头再说看到、刷到、发现

# anti-template-douyin-dm
开头别用「刚看到、刚刷到、刷到个、看到一个、发了条、给你看个、分享个」这类起手

# anti-template-share
开口别用"刚看到、看到、刷到、刚刷到、刚发现、给你分享、分享个"这类起头

# anti-template-social-regex
return /^(我)?(刚才|刚刚|刚|今天|最近)?(刷到|刷了|刷着|看

```

</details>

## P13 · 微信群标题用真实群名，不再显示数字群号（`--only wechat-groupname`，7 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-inbound-groupname` | `lib/gateway.js` | 微信入站：收下 conversation_name / groupName / chat_title，消息对象带上名字 | — |
| 2 | `wechat-dispatch-title` | `lib/gateway.js` | dispatch：微信群把群名一起交给 ensureSession，建会话时标题就是群名 | — |
| 3 | `wechat-dispatchinner-title` | `lib/gateway.js` | dispatchInner：本轮 chat 也带群名（回复时的标题 / 记账都按它） | — |
| 4 | `wechat-retitle-method` | `lib/gateway.js` | 新增 retitleWechatSession：群与私聊的会话标题都改成真名字（群名 / 好友备注） | — |
| 5 | `wechat-retitle-on-resume` | `lib/gateway.js` | 恢复已有微信群会话时，用入站群名把标题改回真名 | — |
| 6 | `wechat-no-outbound-swap` | `lib/gateway.js` | 微信出站不再偷偷把静态图换成另一张动图（两边看到的表情才对得上） | — |
| 7 | `wechat-retitle-per-inbound` | `lib/gateway.js` | 每条微信入站都对一次标题（群名 / 好友备注迟到也能刷新） | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-inbound-groupname
conversationName ?? payload?.groupName

# wechat-dispatch-title
const agent = await this.ensureSession({ channelId, chatType: first.chatType, targetId: first.targetId, title: first.chatType === 'private' ? first.nickname : String(first.title ?? '')

# wechat-dispatchinner-title
const chat = { channelId, chatType: first.chatType, targetId: first.targetId, title: first.chatType === 'private' ? first.nickname : String(first.title ?? '')

# wechat-retitle-method
async retitleWechatSession(row, chat) {

# wechat-retitle-on-resume
await this.retitleWechatSession(row, owner);

# wechat-no-outbound-swap
this.wechatConfig().stickerOutboundSwap === true

# wechat-retitle-per-inbound
[FS-WECHAT-TITLE] 每条入站都对一次标题

```

</details>

## P14 · 朋友圈 —— dsh 出文案，鲸鱼只负责点发表（`--only moments`，2 处）

另有整文件模块：`assets/moments.js` → 插件 `lib/`（channels.wechat.js 落到 lib/channels/；内容变了要同步升脚本里的版本戳，见维护约定）。

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `moments-import` | `lib/index.js` | index 引入朋友圈模块 | — |
| 2 | `moments-wire` | `lib/index.js` | index 启动时挂上朋友圈发表（受 wechat.moments.enabled 控制） | — |

<details><summary>锚点原文（marker）</summary>

```text
# moments-import
// [FS-MOMENTS-IMPORT]

# moments-wire
// [FS-MOMENTS]

```

</details>

## P15 · 微信里也能发语音 —— [语音] 标记 + 合成下发（`--only wechat-voice`，4 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-voice-signature` | `lib/voice.js` | 语音 —— voiceLines 认 canVoice：平台自己就能发语音时不走「发不了」分支 | — |
| 2 | `wechat-voice-branch` | `lib/voice.js` | 语音 —— 「能不能发」的判据：QQ 或平台自己支持语音（微信走鲸鱼语音网关） | — |
| 3 | `wechat-voice-comment` | `lib/voice.js` | 语音 —— 注释同步：微信也算能发 | — |
| 4 | `wechat-voice-index` | `lib/index.js` | 微信 —— replyIsWechat 分支补语音指令（以前模型从来不知道能写 [语音] 段） | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-voice-signature
canVoice = false }) {

# wechat-voice-branch
where === 'QQ' || canVoice === true

# wechat-voice-comment
QQ / 微信（canVoice）

# wechat-voice-index
[FS-WECHAT-VOICE]

```

</details>

## P16 · 群名匹配归一化 —— 带空格 / 符号也能对上（`--only wechat-groupmatch`，1 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-group-match-normalize` | `lib/gateway.js` | 群白名单匹配归一化：@chatroom 后缀与纯数字群号视为同一个群 | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-group-match-normalize
cfg.groupAllowList.some((x) => norm(x) === id)

```

</details>

## P17 · 面板看微信链路状态 + 一键拉起（`--only wechat-services`，2 处）

另有整文件模块：`assets/wechat-services.js` → 插件 `lib/`（channels.wechat.js 落到 lib/channels/；内容变了要同步升脚本里的版本戳，见维护约定）。

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-services-import` | `lib/routes.js` | 微信服务 —— routes.js 引入服务开关路由 | — |
| 2 | `wechat-services-dispatch` | `lib/routes.js` | 微信服务 —— routes.js 把 /channels/wechat-services 转给服务开关模块 | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-services-import
import { handleWechatServicesRoute }

# wechat-services-dispatch
handleWechatServicesRoute({ method, path, req, send

```

</details>

## P18 · 主动开口别复读 —— 守卫 6 小时 + 主动间隔 3 真实小时 + 理由扰动（`--only proactive-norepeat`，8 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `proactive-norepeat-consts` | `lib/gateway.js` | 跨条复读守卫常量 —— 6 小时窗口 / 短句也拦 / 记录留 400 条 | — |
| 2 | `proactive-norepeat-drop` | `lib/gateway.js` | dropRepeats —— 窗口 2 分钟 → 6 小时，取消 12 字以下短句豁免（A） | — |
| 3 | `proactive-norepeat-note-window` | `lib/gateway.js` | noteSent —— 记录窗口同步 6 小时 | — |
| 4 | `proactive-norepeat-avoid` | `lib/gateway.js` | 主动开口 —— 把最近自己说过的话摘给模型并要求换话题（C） | — |
| 5 | `proactive-norepeat-prompt` | `lib/gateway.js` | 主动开口提示词 —— 末尾拼上「别撞车」那句 | — |
| 6 | `proactive-norepeat-life-const` | `lib/life.js` | 空闲兜底常量 —— 两次主动开口至少隔 3 真实小时 | — |
| 7 | `proactive-norepeat-life-gap` | `lib/life.js` | 空闲兜底 —— 距上次主动开口不足 3 小时不发 + 理由带扰动（B/C） | — |
| 8 | `proactive-norepeat-life-reason` | `lib/life.js` | 空闲兜底理由 —— 按钟点 + 随机角度生成，不再固定同一句（C） | — |

<details><summary>锚点原文（marker）</summary>

```text
# proactive-norepeat-consts
const REPEAT_GUARD_WINDOW_MS = 6 * 3600_000;

# proactive-norepeat-drop
{ now, windowMs: REPEAT_GUARD_WINDOW_MS, minLen: REPEAT_GUARD_MIN_LEN }

# proactive-norepeat-note-window
while (hist.length > REPEAT_GUARD_KEEP) hist.shift();

# proactive-norepeat-avoid
const avoidLine = recentSelf.length === 0

# proactive-norepeat-prompt
' + avoidLine

# proactive-norepeat-life-const
export const DEFAULT_IDLE_MIN_REAL_GAP_HOURS = 3;

# proactive-norepeat-life-gap
this.idleProactiveReason(), { origin: 'idle' }

# proactive-norepeat-life-reason
idleProactiveReason() {

```

</details>

## P19 · 分享时带上画面与热评，别只丢标题（`--only share-talking`，8 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `share-queue-args` | `lib/life.js` | queueShare 收下热评 / 画面 / 现成分享语 | — |
| 2 | `share-reason-content` | `lib/life.js` | 分享理由带上热评、画面和她自己想好的那句话 | — |
| 3 | `share-intent-caption` | `lib/life.js` | 分享意图存下现成分享语与热评，卡片后面那句话不再空 | — |
| 4 | `share-browse-pass` | `lib/browse.js` | B站/通用浏览分享时把热评、画面、分享语一起传下去 | — |
| 5 | `share-dy-shareline-watch` | `lib/douyin-browse.js` | 抖音 watch：[分享语] 单独取出来，别混进感受 | — |
| 6 | `share-dy-result-watch` | `lib/douyin-browse.js` | 抖音 watch 结果带回 topComments 与 shareLine | — |
| 7 | `share-dy-shareline-loop` | `lib/douyin-browse.js` | 抖音自动刷：同一套 shareLine 取法 | — |
| 8 | `share-dy-result-loop` | `lib/douyin-browse.js` | 抖音自动刷结果也带回 topComments 与 shareLine | — |

<details><summary>锚点原文（marker）</summary>

```text
# share-queue-args
undefined

# share-reason-content
undefined

# share-intent-caption
undefined

# share-browse-pass
undefined

# share-dy-shareline-watch
undefined

# share-dy-result-watch
undefined

# share-dy-shareline-loop
undefined

# share-dy-result-loop
undefined

```

</details>

## P20 · 微信连发几条短消息合并成一次发言（`--only wechat-consecutive`，3 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-consecutive-buffer` | `lib/gateway.js` | 微信入站：同人连发文字先在窗口内攒成一组，到点只决策一次 | — |
| 2 | `wechat-consecutive-method` | `lib/gateway.js` | 微信入站：新增 bufferWechatText（连发合并窗口 + 合并后统一 decide + 记录条数） | — |
| 3 | `wechat-consecutive-hint` | `lib/gateway.js` | 微信入站：合并多条时提示模型「每句都要接」，别只挑一句答 | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-consecutive-buffer
bufferWechatText(m, person, cfg)

# wechat-consecutive-method
bufferWechatText(m, person, cfg) {

# wechat-consecutive-hint
上面 ${batched} 句是连着发过来的

```

</details>

## P21 · 带标签的表情写法在 QQ 侧被当文件名发出，改成正经图片写法（`--only sticker-tagged-img`，1 处）

这一组的改动**不放在 `*-hunks.json` 里**，直接写在 `patch-fish-soul.mjs` 的 `patchStickerTaggedImg()` 内（`replaceOnce` / `replaceFunction`），逐处内容以脚本源码为准。

涉及文件：—。

## P22 · 两三个字的括号动作、看不懂的表情包不再单独发一条（`--only sticker-action`，4 处）

这一组的改动**不放在 `*-hunks.json` 里**，直接写在 `patch-fish-soul.mjs` 的 `patchShortAction()` 内（`replaceOnce` / `replaceFunction`），逐处内容以脚本源码为准。

涉及文件：—。

## P23 · 内核压缩记账提示漏进正文时剥掉，只剩动作也不单发（`--only acp-strip`，2 处）

这一组的改动**不放在 `*-hunks.json` 里**，直接写在 `patch-fish-soul.mjs` 的 `patchAcpStrip()` 内（`replaceOnce` / `replaceFunction`），逐处内容以脚本源码为准。

涉及文件：—。

## P24 · 语音 / 表情的发送概率统一走配置 —— 小数与百分比都认（`--only send-chance`，13 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `P24 frac` | `voice.js` | 概率归一化辅助 frac（0~1，不过 floor） | — |
| 2 | `P24 voice-cfg` | `voice.js` | voiceConfig 新增 chance（默认 0.5） | — |
| 3 | `P24 roll` | `voice.js` | voiceLines 每轮掷一次骰子（默认 50%，掷中记一笔供下轮判连发） | — |
| 4 | `P24 cond` | `voice.js` | 发语音的条件加上骰子（点名要语音的例外） | — |
| 5 | `P24 neg` | `voice.js` | 骰子没中时不再一刀切硬禁，只在上一轮刚发过语音时提醒别连发 | — |
| 6 | `P24 state` | `voice.js` | 设置页状态带上 chance | — |
| 7 | `P24 sticker-cfg` | `stickers.js` | stickerConfig 新增 sendChance（默认 0.15） | — |
| 8 | `P24 sticker-fn` | `stickers.js` | 导出 stickerSendAllowed | — |
| 9 | `P24 import` | `index.js` | index 引入 stickerSendAllowed | — |
| 10 | `P24 wx` | `index.js` | 微信表情指令改成按概率给 | — |
| 11 | `P24 wx-rule` | `index.js` | 骰子没中时微信规则明说别发表情（命中时上限 2→1） | — |
| 12 | `P24 schema-voice` | `config-schema.js` | 配置项 voice.chance（默认 0.25） | — |
| 13 | `P24 schema-sticker` | `config-schema.js` | 配置项 stickers.sendChance（默认 0.15） | — |

<details><summary>锚点原文（marker）</summary>

```text
# P24 frac
FS-SEND-CHANCE-NUM

# P24 voice-cfg
FS-SEND-CHANCE-VOICE-CFG

# P24 roll
FS-SEND-CHANCE-ROLL

# P24 cond
asked || (hit && (

# P24 neg
FS-SEND-CHANCE-NEG

# P24 state
chance: c.chance

# P24 sticker-cfg
FS-SEND-CHANCE-STICKER

# P24 sticker-fn
FS-SEND-CHANCE-STICKER-FN

# P24 import
stickerConfig, stickerSendAllowed } from './stickers.js'

# P24 wx
FS-SEND-CHANCE-WX

# P24 wx-rule
这轮先别发表情

# P24 schema-voice
FS-SEND-CHANCE-SCHEMA-VOICE

# P24 schema-sticker
FS-SEND-CHANCE-SCHEMA-STICKER

```

</details>

## P25a · 群消息回复被投到私聊 —— 出站严格比对会话 id（`--only chatstrict`，1 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `undefined` | `gateway.js` | 群会话的 target 只认入站会话 id（targetId / conversationId / chatId）： | — |

<details><summary>锚点原文（marker）</summary>

```text
# undefined
undefined

```

</details>

## P25b · 微信群里就地改群设定（接话 / 备注）（`--only wechat-groupset`，5 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-groupset-list` | `lib/routes-v09.js` | 群设置页列出微信群（群名 / 接话开关 / 群设定） | — |
| 2 | `wechat-groupset-notekey` | `lib/routes-v09.js` | 群设定接口放行微信群的键 wechat:<群号>@chatroom | — |
| 3 | `wechat-groupset-state` | `lib/routes-v09.js` | 群设置状态带上微信接话名单 | — |
| 4 | `wechat-groupset-prompt` | `lib/behavior.js` | 微信群的群设定也注进提示词 | — |
| 5 | `wechat-groupset-ui` | `lib/client.behavior.js` | 群设定卡片支持微信群的接话勾选 | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-groupset-list
[FS-WECHAT-GROUPSET-LIST]

# wechat-groupset-notekey
[FS-WECHAT-GROUPSET-NOTEKEY]

# wechat-groupset-state
[FS-WECHAT-GROUPSET-STATE]

# wechat-groupset-prompt
[FS-WECHAT-GROUPSET-PROMPT]

# wechat-groupset-ui
[FS-WECHAT-GROUPSET-UI]

```

</details>

## P26 · 跨群同备注算同一个人 + 群列表就地改设定（`--only wechat-sameperson`，5 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `wechat-groupset-note` | `lib/routes.js` | 微信页群列表下发群设定（读 kv.group.notes 的 wechat:<群号>@chatroom） | — |
| 2 | `wechat-groupset-note-ui` | `lib/client.wechat.js` | 微信页群列表每行可展开改群设定（失焦写 /groups/note） | — |
| 3 | `wechat-groupset-note-row` | `lib/client.wechat.js` | 微信页群行渲染带上群设定入口与输入框 | — |
| 4 | `wechat-sameperson-fn` | `lib/db.js` | 跨群同备注算同一个人：wxid 与纯数字 id 两种写法并到同一个 person | — |
| 5 | `wechat-sameperson-join` | `lib/db.js` | 认人前先跑一次同备注归并 | — |

<details><summary>锚点原文（marker）</summary>

```text
# wechat-groupset-note
[FS-WECHAT-GROUPDATE-API]

# wechat-groupset-note-ui
[FS-WECHAT-GROUPDATE-EDIT]

# wechat-groupset-note-row
[FS-WECHAT-GROUPDATE-ROW]

# wechat-sameperson-fn
[FS-WECHAT-SAMEONE-DEF]

# wechat-sameperson-join
[FS-WECHAT-SAMEONE-CALL]

```

</details>

## P27 · 语音 / 表情门控 —— 段内标记都认，一轮只掷一次，点名要就豁免（`--only voice-sticker`，3 处）

这一组的改动**不放在 `*-hunks.json` 里**，直接写在 `patch-fish-soul.mjs` 的 `patchVoiceStickerGate()` 内（`replaceOnce` / `replaceFunction`），逐处内容以脚本源码为准。

涉及文件：`lib/gateway.js` / `lib/index.js`。

## P28 · 点名要语音时必须真发（`--only voice-must`，1 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `voice-must-speak` | `lib/voice.js` | 语音 —— 点名要语音改成强指令：这一轮必须真写出 [语音]，不许以嗓子哑 / 不方便 / 在忙推脱；点名轮不再受 speak 配置与概率门控限制 | — |

<details><summary>锚点原文（marker）</summary>

```text
# voice-must-speak
[FS-VOICE-MUST-SPEAK]

```

</details>

## P29 · 语音链路埋点 —— 能查为什么这轮没发出去（`--only voice-trace`，6 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `voice-trace-vjs` | `lib/voice.js` | 语音取证埋点 —— voice.js 写本地 trace 日志（不写就永远只能靠猜断点在哪） | — |
| 2 | `voice-trace-lines` | `lib/voice.js` | 语音取证埋点 —— voiceLines 每轮记 asked / ttsReady / 点名原文 | — |
| 3 | `voice-trace-p28` | `lib/voice.js` | 语音取证埋点 —— P28 强指令真正下发时记一条 | — |
| 4 | `voice-trace-gw-import` | `lib/gateway.js` | 语音取证埋点 —— gateway.js 引入同一套 trace | — |
| 5 | `voice-trace-gw-scan` | `lib/gateway.js` | 语音取证埋点 —— 记下模型原文有没有 [语音]（入库前标记会被剔掉） | — |
| 6 | `voice-trace-gw-tts` | `lib/gateway.js` | 语音取证埋点 —— 正则命中 / mood 是否拦 / TTS 出多少字节 / 失败原因 | — |

<details><summary>锚点原文（marker）</summary>

```text
# voice-trace-vjs
[FS-VOICE-TRACE] 语音全链路取证埋点

# voice-trace-lines
[FS-VOICE-TRACE] 每轮先记一条

# voice-trace-p28
[FS-VOICE-TRACE] P28 强指令真的下发时记一条

# voice-trace-gw-import
[FS-VOICE-TRACE] 语音识别埋点

# voice-trace-gw-scan
[FS-VOICE-TRACE] 模型原文到底有没有

# voice-trace-gw-tts
[FS-VOICE-TRACE] 正则命中之后

```

</details>

## P30 · 别把自己的语音当成对方发来的（`--only voice-noecho`，1 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `voice-noecho` | `gateway.js` | 语音段已合成 record 后，文字不得再进文字出站列表（同一句不再既发语音又发文字） | — |

<details><summary>锚点原文（marker）</summary>

```text
# voice-noecho
FS-VOICE-NO-ECHO

```

</details>

## P31 · 不拿「嗓子哑」这类声音状态推脱（`--only voice-noself`，4 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `voice-noself-const` | `voice.js` | 新增 VOICE_SELF_BAN 常量：不许提嗓子 / 声音 / 哑 / 不方便说话 | — |
| 2 | `voice-noself-p28` | `voice.js` | P28 点名要语音的强指令分支拼上禁提嗓子硬约束 | — |
| 3 | `voice-noself-chance` | `voice.js` | 骰子命中允许发语音的分支拼上禁提嗓子硬约束 | — |
| 4 | `voice-noself-cant` | `voice.js` | 发不了语音只能打字的分支拼上禁提嗓子硬约束 | — |

<details><summary>锚点原文（marker）</summary>

```text
# voice-noself-const
FS-VOICE-NOSELF

# voice-noself-p28
VOICE_SELF_BAN_A

# voice-noself-chance
VOICE_SELF_BAN_B

# voice-noself-cant
VOICE_SELF_BAN_C

```

</details>

## P32 · 上下文读不到就回捞持久存档，别静默空跑（`--only ctx-recall`，4 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `ctx-recall-import` | `lib/index.js` | 上下文兜底 —— index.js 引入 fs，为兜底日志落盘做准备 | — |
| 2 | `ctx-recall-helper` | `lib/index.js` | 上下文兜底 —— 落盘日志助手（ctx-fallback.log） | — |
| 3 | `ctx-recall-beginturn` | `lib/index.js` | 上下文兜底 —— 内存环形缓冲为空时从 chat-archive 回捞最近 12 句（不许静默空上下文） | — |
| 4 | `ctx-recall-block` | `lib/index.js` | 上下文兜底 —— 每轮把最近 8 句原话注入瞬态块（不依赖内存、不依赖压缩摘要） | — |

<details><summary>锚点原文（marker）</summary>

```text
# ctx-recall-import
[FS-CTX-LOG] 上下文兜底日志落盘

# ctx-recall-helper
[FS-CTX-LOG] 上下文兜底的落盘日志

# ctx-recall-beginturn
[FS-CTX-RECALL] 内存里的「最近几句」只有进程内环形缓冲

# ctx-recall-block
[FS-CTX-RECENT-TURNS] 最近几轮原文

```

</details>

## P33 · 上下文投影缓存自检并落日志（`--only ctx-selfcheck`，5 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `ctx-selfcheck-import` | `lib/index.js` | 投影缓存自检 —— index.js 补 statSync，体检要看缓存 mtime | — |
| 2 | `ctx-selfcheck-fn` | `lib/index.js` | 投影缓存自检 —— 启动体检 + 每会话一次在位检查，问题逐条落盘（logs\projcache-selfcheck.log） | — |
| 3 | `ctx-selfcheck-boot` | `lib/index.js` | 投影缓存自检 —— 网关起来后跑一次 boot 体检 | — |
| 4 | `ctx-selfcheck-turn` | `lib/index.js` | 投影缓存自检 —— 每会话首次进轮次时检查缓存文件在位 | — |
| 5 | `ctx-selfcheck-inject` | `lib/index.js` | 投影缓存自检 —— 每会话首次注入原话留痕，作为 P32 运行期证据 | — |

<details><summary>锚点原文（marker）</summary>

```text
# ctx-selfcheck-import
[FS-CTX-SELFCHECK] 投影缓存自检要看 mtime

# ctx-selfcheck-fn
[FS-CTX-SELFCHECK] 投影缓存只读自检

# ctx-selfcheck-boot
[FS-CTX-SELFCHECK] 启动即体检

# ctx-selfcheck-turn
[FS-CTX-SELFCHECK] 每会话一次

# ctx-selfcheck-inject
[FS-CTX-SELFCHECK] 每会话首次成功注入留一行痕

```

</details>

## P34 · 群消息「这话冲谁说的」判定 —— 被点名通道 / 主动插话通道分开，@别人不再当成叫她（`--only addressing`，9 处）

| # | 锚点名 | 文件 | 改了什么 | 上游接管判定 |
| --- | --- | --- | --- | --- |
| 1 | `p34-file` | `lib/addressing.js` | 新增 lib/addressing.js（判定模块，纯函数，不连网不读库） | — |
| 2 | `p34-gw1` | `lib/gateway.js` | P34 gateway.js：引入 classifyAddress / addressingConfig / interjectSkipReason，并加 @ 目标 uid 收集函数 | — |
| 3 | `p34-gw2` | `lib/gateway.js` | P34 gateway.js：微信入站带上 atIds / 引用她 / replyId，不再只信一个 mentioned 布尔 | — |
| 4 | `p34-gw3` | `lib/gateway.js` | P34 gateway.js：群判定换成 classifyAddress（引用她 > @她 > @uid > @token > 叫名字），@别人单列 other；按平台读取 addressing 配置 | — |
| 5 | `p34-gw4` | `lib/gateway.js` | P34 gateway.js：「该收这条」的点名闸门只认 called（@别人不再顶开闸门） | — |
| 6 | `p34-gw5` | `lib/gateway.js` | P34 gateway.js：回复原因带证据 + 主动插话先绕开「在跟别人说话」/ 一问一答接力 + 群判定留痕 | — |
| 7 | `p34-gw6` | `lib/gateway.js` | P34 gateway.js：新增 selfIdsOf / quickExchangeAt 两个判定辅助 | — |
| 8 | `p34-gw7` | `lib/gateway.js` | P34 gateway.js：群判定留痕 / 插话让路的收尾小改 | — |
| 9 | `p34-cooldown-seconds` | `lib/gateway-util.js` | P34 gateway-util.js：插话冷却支持秒（wechat.interject.cooldownSeconds 优先，600 秒 = 10 分钟） | — |

<details><summary>锚点原文（marker）</summary>

```text
# p34-file
[FS-ADDRESSING]

# p34-gw1
[FS-ADDRESSING]

# p34-gw2
[FS-ADDRESSING]

# p34-gw3
[FS-ADDRESSING]

# p34-gw4
[FS-ADDRESSING]

# p34-gw5
[FS-ADDRESSING]

# p34-gw6
[FS-ADDRESSING]

# p34-gw7
[FS-ADDRESSING]

# p34-cooldown-seconds
[FS-ADDRESSING-COOLDOWN]

```

</details>

## 设置里「个人插件」页显示几处（探针口径）

设置 → 系统 → 个人插件 那一页读的是 `assets/plugins-route.js` 里内联的 `PATCH_GROUPS`（探针：靠一段「只有打过才出现」的代码判断在不在），**按功能合并**，条数与上面的锚点数不是一一对应。核对时别拿两边的数字硬对。

| 组 | 锚点 / 改动处数（补丁器） | 页面探针条数 | 差异 |
| --- | --- | --- | --- |
| P1 | 23 | 6 | 少 17 条（合并成功能项） |
| P2 | 6 | 4 | 少 2 条（合并成功能项） |
| P3 | 3 | 2 | 少 1 条（合并成功能项） |
| P4 | 6 | 5 | 少 1 条（合并成功能项） |
| P5 | 26 | 12 | 少 14 条（合并成功能项） |
| P6 | 9 | 10 | 多 1 条（一处拆成多项） |
| P7 | 26 | 23 | 少 3 条（合并成功能项） |
| P8 | 29 | 22 | 少 7 条（合并成功能项） |
| P9 | 26 | — | 页面未覆盖该组 |
| P10 | 11 | — | 页面未覆盖该组 |
| P11 | 2 | — | 页面未覆盖该组 |
| P12 | 5 | — | 页面未覆盖该组 |
| P13 | 7 | — | 页面未覆盖该组 |
| P14 | 3 | — | 页面未覆盖该组 |
| P15 | 4 | — | 页面未覆盖该组 |
| P16 | 1 | — | 页面未覆盖该组 |
| P17 | 3 | — | 页面未覆盖该组 |
| P18 | 8 | — | 页面未覆盖该组 |
| P19 | 8 | — | 页面未覆盖该组 |
| P20 | 3 | — | 页面未覆盖该组 |
| P21 | 23 | — | 页面未覆盖该组 |
| P22 | 23 | — | 页面未覆盖该组 |
| P23 | 23 | — | 页面未覆盖该组 |
| P24 | 13 | — | 页面未覆盖该组 |
| P25a | 1 | — | 页面未覆盖该组 |
| P25b | 5 | — | 页面未覆盖该组 |
| P26 | 5 | — | 页面未覆盖该组 |
| P27 | 23 | — | 页面未覆盖该组 |
| P28 | 1 | — | 页面未覆盖该组 |
| P29 | 6 | — | 页面未覆盖该组 |
| P30 | 1 | — | 页面未覆盖该组 |
| P31 | 4 | — | 页面未覆盖该组 |
| P32 | 4 | — | 页面未覆盖该组 |
| P33 | 5 | — | 页面未覆盖该组 |
| P34 | 9 | — | 页面未覆盖该组 |

页面上某一组显示「已打 N / M」，N 是按探针数出来的；锚点数以本文件为准。探针漏了某处时，页面会少报，但补丁器 `--check` 仍然会管到那一处。

## 维护约定

| 场景 | 该改哪里 |
| --- | --- |
| 新增 / 删除一处锚点 | 改 `assets/<组>-hunks.json`，重跑本脚本生成 docs/patches.md，并把 README 清单里的处数同步 |
| 改了某处 `new` 的内容 | 把上一版 `new` 原文写进该条 `upgradeOld`，否则老机器会停在旧文案（判 `ALREADY` 被挡住） |
| 改 `assets/plugins-route.js` | 同步升 `patch-fish-soul.mjs` 里的 `PLUGINS_ROUTE_VER`，否则新逻辑落不了地 |
| 改 `assets/douyin-proactive.js` | 插件真身 `lib/douyin-proactive.js` 要同步，否则重跑补丁会判漂移 |
| 上游已原生实现 | 该条 `upstreamFixed.present` 写上「上游做了长什么样」，运行时自动退役、不再维护 |
