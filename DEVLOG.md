# 沐界输入法开发记录

## 2026-12-08 优化方向总表（持续推进）

> 来源标注：D=README/DEVLOG 既有待办；C=本次核对代码/配置新增。状态：待办 / 进行中 / 待设备验证 / 受阻。


### 实施记录（2026-12-08）
- 编辑态：新增 `components/EditMenu.ets`；`PinYinView` 工具栏加「编辑」；`Index` 增加 `isEditMode` 分支与全高布局。使用 API 11 已提供的 `moveCursor` / `selectByMovement` / `selectByRange` / `sendExtendAction`。
- 空格滑动灵敏度：`SpaceItem` 读取 `cursorStep`（默认 18）；`KeySetView` 增加 8–36vp 滑杆并持久化。
- 符号页：`symbolSourceListData` 用 、；：？！…— 替换 ~ √ ∏ ∆ ℅ ¢ ™。
- Emoji 持久化：`EmojiMenu` 读写 `preferences('homeime')`。
- 大小写统一：17 个 `.ets` 导入改为 `StyleConfiguration` / `KeyboardKeyData`。
- README 同步：包名 `com.local.homeime`/0.1.0、OpenHarmony API 11、九键、编辑态、持久化、签名脚本。
- 构建：`bash scripts/build.sh` 通过（ArkTS 编译 3.6s，BUILD SUCCESSFUL；NAPI 校验告警为既有项）。
- 实机验证（LHT16，2026-12-08 22:39）：签名安装成功；切到 homeime 后输入 `nihao` → 候选「你好/你/拟/尼/呢…」，点「你好」成功插入浏览器地址栏；「编辑」面板全部控件正常渲染；设置面板滚动后可见「空格滑动灵敏度 18vp」滑杆。
- 设置面板补充 `Scroll`：新增第二根滑杆后内容超出键盘面板高度，底部被裁切，实测修复。
- 注意：`hdc install -r` 重装 HAP 后默认输入法会重置为 Kika，需在引导页第二步重新切换（既有行为，非回归）。
- 2026-12-08 设备验证第二轮：导航栏避让通过（几何贴合）；候选压测通过（长串单键 3–8ms）；用户词典修复并验证通过（路径、选词后 flush、候选 0 整句学习），实测 40B→82B→重启→120B。
- 仍待决策：英文联想词源、词典与 Emoji 许可；预上屏受 API 11 限制。

### P0 合规与文档（发布前硬门槛）
| 项 | 来源 | 状态 | 说明 |
| --- | --- | --- | --- |
| 词典三件套许可核实（rawdict_utf16、valid_utf16、dict_pinyin.dat） | D | 待办 | README 第八章标注未核实，发布前必须确认再分发条件 |
| Emoji 数据许可（来源 OpenBoard，GPL-3.0） | D | 受阻 | 需确认许可/补署名，或替换为可再分发数据源，待决策 |
| README 与本地工程同步 | C | 已完成（2026-12-08） | 已更新包名/版本、SDK 11、9 键、Emoji 持久化、设置项、签名脚本、vendor 与 AppStorage 键 |

### P1 编辑能力（对照 kika，未实施）
| 项 | 来源 | 状态 | 说明 |
| --- | --- | --- | --- |
| 预上屏（preedit） | D | 受阻 | 设备 API 11（OpenHarmony 4.1 d.ts）中 `setPreviewText`/`finishTextPreview` 0 命中，需 API 12+；`KeyboardController` 内相关代码是上游样例注释，当前设备无法启用 |
| 编辑态方向键 + 选区 | D | 已完成（2026-12-08） | 新增 `components/EditMenu.ets` 与工具栏「编辑」入口：四向移动、选左/选右、行首/行尾、全选/复制/剪切/粘贴、删除/空格 |

### P2 输入质量
| 项 | 来源 | 状态 | 说明 |
| --- | --- | --- | --- |
| 用户词典学习链路实测 | C | 已完成（2026-12-08） | 修复三处：①路径缺斜杠（`filesusr_dict.dat`→`files/usr_dict.dat`）；②选词提交后调用 `nativeImFlushCache` 落盘；③恢复 AOSP 语义，候选 0 整句也学习（`fixed_lmas_no1_` 置 0）。实测：40B→82B（今天天气很好）→重启 IME→120B（我要回家），加载/学习/持久化均正常 |
| 英文联想/候选 | D | 待办 | 当前英文直接上屏；需先定词源（内置词表或引擎扩展）与候选 UI 方案 |
| 候选 200 上限压测 | C | 已完成（2026-12-08） | 实测 19 键长串（woxiangchifan / jintiantianqihenhao）：worker 收到按键到候选更新 3–8ms（均值 4.5ms），无卡顿；200 上限未成为瓶颈 |

### P3 交互细节
| 项 | 来源 | 状态 | 说明 |
| --- | --- | --- | --- |
| 符号页常用中文符号前置（、；：？！…—） | D | 已完成（2026-12-08） | 7 个常用中文符号替换低频符号（~ √ ∏ ∆ ℅ ¢ ™），保持 28 个总数与三行布局 |
| 空格滑动灵敏度设置项 | D | 已完成（2026-12-08） | 设置面板新增 8–36vp 滑杆，写入 `preferences('homeime')` 的 `cursorStep`；`SpaceItem` 改为读取该值 |
| Emoji 最近使用/分类持久化 | D | 已完成（2026-12-08） | 写入 `preferences('homeime')`（`emojiRecentJson`/`emojiActiveCategory`），启动优先读取，AppStorage 继续镜像 |

### P4 工程质量
| 项 | 来源 | 状态 | 说明 |
| --- | --- | --- | --- |
| `styleConfiguration` 导入大小写统一 | D | 已完成（2026-12-08） | 17 个文件统一为 `StyleConfiguration` / `KeyboardKeyData`，全仓无小写导入 |
| 导航栏避让日志核对 | D | 已完成（2026-12-08） | 实测窗口几何：键盘 `[0,1620]-[1080,2300]`，系统导航栏 `[0,2300]-[1080,2408]`，贴合无重叠/无空隙；系统负责上移面板，无需额外 padding |


### 26 键紧凑化（同日）
- 字母行 `Row space 6→3`，字母键左右 margin `3→1`（键宽 layoutWeight 自动变宽）；底排功能键 margin 同样收到 1。
- 实机对比：q-p 行间距约减半，键面变宽，仍保留按压反馈与九键/符号页一致性。

## 2026-12-08 视觉统一 + 自适应面板

- 面板高度随内容变化：空闲（24vp 工具条 + 键盘）与输入态（36vp 工具条 + 候选）分别按内容计算，底部固定；候选卡片再临时 +104vp。避免顶部留白。
- 空闲工具栏收成 24vp 图标细条（编辑/设置/表情/收起），输入时恢复完整条形；新增 `ic_settings.svg`、`ic_edit.svg`。
- 尺寸 token：键高 48→52vp、字母 20→23fp、九键字母 19→21、九键键高 36→40vp、空格 120→132vp、body 200→216vp、行距更紧。
- 主题：浅色面板 `#EDEFF3`、工具条 `#F7F8FA`、功能键 `#DDE2EA`；暗色同步收敛；shift 圆角统一 10；面板顶部 16vp 圆角收口。
- 性能：面板高度仅在布局档位变化时 resize，不再每次按键重算。
- 实机验证：空闲细条/图标入口、输入展开、设置面板、候选卡片均正常。

## 2026-12-08 候选浮层卡片

- 候选栏右侧「>」改为浮层卡片：IME 面板临时向上加高 260px，键盘保持可见；卡片 5 列 × 2 行可滚动，首选高亮，顶部显示拼音与「收起」。
- 选择候选或点「收起」后卡片关闭，面板高度恢复原位。
- 实现：`KeyboardController.setCandidateCardVisible()`（panel.resize/moveTo）、新增 `components/CandidateCard.ets`、`Index` 用 `isMoreText` 驱动；`SelectText` 移除原全屏网格分支，候选行保持 30vp。
- 实机验证：弹出/两行展示/选词回填/面板复原均正常。
- 2026-12-09 修正：卡片打开时隐藏下方候选行（原先卡片 2 行 + 候选行 = 3 行重复）；卡片高度 104→120vp，候选改为白色圆角单元、首选蓝色高亮，头部加分隔线。

## 2026-12-08 UI 改进（P1）

- 工具栏：编辑/设置改为胶囊按钮（stateEffect 按压反馈），编辑态高亮；右侧控件区 120→190vp。
- 候选栏：首选候选加底色圆角 + Medium 字重，明确默认选择；展开网格同步。
- 九键：底排新增「，」「。」窄键（36vp）与 `?123 / 中英 / 空格 / 删除 / 完成` 同排；空格收窄 90vp，修复「完成」被挤出屏幕。
- 空格滑动：滑动移光标时工具栏左侧显示「← 移动光标 →」（700ms），替代静默移动。
- 实机验证（LHT16）：26 键/九键布局、候选高亮、滑动提示均正常；截图见会话记录。

## 2026-11-24 候选长句核实 + 词典重建工具链

### 结论：中文候选长句引擎层已支持，待办过期
- 用设备端探针（加载 `dict_pinyin.dat` → `im_search` → `im_get_candidate`）实测：
  - `woxiangchifan` → 候选[0]「我想吃饭」，`im_choose(0)` 一次固定全部 4 音节并整句返回；
  - `jintiantianqihenhao` → 「今天天气很好」；`zhongguoren` → 「中国人」；`nihaoma` → 「你好吗」。
- ETS 链路完整：`worker.chooseAndUpdate` 在 `canDoPrediction()`（全部音节已固定）时把整句经
  `PinyinResultMessage` 提交 `insertText`；候选 0 号即整句（`imGetChoiceList` 已剥掉 fixed 前缀）。
- 即：**长句解码与整句上屏现在就能用**，之前待办「中文候选长句仍未做」不成立（英文联想仍未做）。

### 词典溯源（重要，2026-11-25 更正）
- 运行时 `rawfile/dict_pinyin.dat` **就是由仓内 `cpp/data/rawdict_utf16_65105_freq.txt` 构建的**：
  用仓内 share/ 源码 + 仓内 rawdict 重建出的 dat 与 shipped **md5 完全一致**（53e5e643…，1068442 字节）。
- 更正：此前记录「rawdict 全部为单字条目（0 条词组）」是错的——当时的 iconv 检测在本机根本没生效（无 iconv），结论无效。
  用 node 按 UTF-16LE 重新解码核实（**空格分隔，不是 tab**）：65105 条 = 17037 单字 + 48068 词组
  （2 字 34070 / 3 字 7372 / 4 字 6626，如「爸爸」「八百」「欧洲市场」），rawdict 本身含词组，与 md5 一致自洽。
- 另核实：用 rime `pinyin_simp` 派生 rawdict（61595 条，OpenCC TSCharacters 过滤繁体）也能重建出可加载词典，
  长句候选与 shipped 一致——可作为替代词典源。
- 重建工具链留在 `tools/dict-rebuild/`（convert.js 生成 rawdict，构建/探针二进制在设备端跑）。

### 设备端跑原生工具的坑（LHT16）
- OHOS SDK llvm 交叉编译 aarch64-linux-ohos **动态**二进制可在 `/data/local/tmp` 直接运行
  （`LD_LIBRARY_PATH=/system/lib64`）；**静态**链接的二进制一律 Signal 11，不要用 `-static`。
- 该设备无 32 位运行环境（armv7 二进制报 No such file or directory），只能 aarch64。
- `DictList::save_list` 用 `sizeof(size_t)` 写、`load_list` 用 `sizeof(uint32)` 读：
  在 64 位主机/工具里构建词典必须把 save 端改成 uint32（tools 里已带补丁版 dictlist_save32.cpp），
  否则产出的 dat 加载时 trie 段错位（读出的节点数是 ASCII 乱码值）。
- hdc 坑：`hdc file send 本地文件 /目标/不存在路径` 会把目标建成**目录**（文件落在目录内、沿用源文件名）；
  要发送成文件需先 `mkdir -p` 后 send 到 `目录/文件名`，或利用该目录语义 send 到 `目录/`。

### 待办（修订）
- 编辑态增强（对照 kika 上游实现）：独立方向键移动光标 + 选区模式（选中文本后删除/替换）；目前只有空格键左右滑动移光标。
- 预上屏（对照 kika 上游实现）：支持未确认内容的预上屏态与整体确认/替换（如输入 `hel` 触发预上屏、回车确认整体替换），目前为直接上屏、无预上屏态。
- 符号页：底排 `<` `>` `.` 在中文态已经由 PunctuationAdapter 适配为全角 `《` `》` `。`（显示与上屏一致），
  剩余是可选优化：把常用中文符号（、；：？！…—）直接排进符号网格，减少翻页。
- 空格滑动灵敏度可做成设置项。
- 英文联想仍未做。
- 导航栏：`resolveScreenBottom()` 现已尝试 `getLastWindow` + 避让区并有 displayHeight 兜底，
  待在目标机型核对日志确认生效后再关闭此条。

## 2026-11-18 布局与交互改进

### 本次改动
- 九键：字母键增加按压反馈；数字移到左上角，字母放大（19fp），标点键显示 `，。？`。
- 九键：长按 `1`（450ms）直接进入符号键盘；短按仍循环 `，。？`。
- 工具栏：高度 26→36vp，左侧显示 `拼音 · 九键/全键`，设置入口改为文字「设置」，图标点击区 40x40。
- 候选栏：高度 26→30vp，候选字号 19fp，增加上下细分隔线。
- 面板：竖屏高度 660→680px（272vp），横屏 700→740px（296vp）。
- 空格键：左右滑动移动光标（每 18vp 一步），滑动后不插入空格。
- 回车键：按 `enterKeyType` 显示 前往/搜索/发送/下一项/完成/上一项；其余显示 ↵。
  - **枚举坑**：SDK `EnterKeyType` 是 `UNSPECIFIED=0, NONE=1, GO=2, SEARCH=3, SEND=4, NEXT=5, DONE=6, PREVIOUS=7`，不是从 GO=1 开始。
- 符号页：第三行由 `Row` 改为 `Flex SpaceBetween`，修复删除键被挤出屏幕。
- 底部功能键统一 `height('100%')`，避免 48vp 行高内出现 50vp 键导致的裁切。

### 导航栏避让（三键导航）
- 系统设置：设置 → 系统 → 系统导航方式 → 关闭「手势导航开关」，即可恢复底部 ◁ ○ □。
- 实测 WindowManager 会整体上移 IME 面板：
  - 导航栏 `SystemUi_NavigationB` 矩形 `[0,2300,1080,108]`
  - 键盘 `softKeyboard1` 矩形 `[0,1620,1080,680]`（底部 2300，正好让开）
- `getLastWindow()` 在输入法扩展里会报 `1300002`，拿不到窗口/避让区；不要依赖它做精确 inset。当前做法是保留 `displayHeight` 兜底，由系统完成避让；竖屏下若系统不上移，再按 `displayHeight*0.045` 兜底减掉导航栏。
- 结论：三键导航开启后，九键/26 键底排都在导航栏上方，无需在 UI 里额外加 padding（否则会二次上移留白）。

### 构建/安装
```bash
cd /d/ohos-homeime
. scripts/env.sh
"$OHOS_NODE" "$HVIGOR_CLI" --mode module -p product=default -p buildMode=debug assembleHap
cp entry/build/default/outputs/default/entry-default-unsigned.hap build-artifacts/entry-unsigned.hap
bash scripts/sign.sh
hdc install -r build-artifacts/entry-signed.hap
```
安装后 IME 会重置为 Kika，需重新启用/切换 homeime。
