#!/usr/bin/env python3
"""Generate synthetic screenshots used for visual QA and OCR classification.

All content here is fictional and exists only to exercise the app. It never
touches the real Desktop or any personal screenshot.
"""

from __future__ import annotations

import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "source"
HTML_DIR = ROOT / "html"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

COMMON = """
*{box-sizing:border-box}
html,body{margin:0;width:100%;height:100%;overflow:hidden;font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Helvetica Neue",Arial,sans-serif;color:#1d2420}
"""


def page(body: str, extra_css: str = "") -> str:
    return f"""<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">
<style>{COMMON}{extra_css}</style></head><body>{body}</body></html>"""


FIXTURES: list[tuple[str, int, int, str]] = []


def add(name: str, width: int, height: int, html: str) -> None:
    FIXTURES.append((name, width, height, html))


# 1. Chat — WeChat-like conversation.
add(
    "截屏2026-11-02 10.32.18.png",
    1440,
    900,
    page(
        """
<div class="app">
  <div class="rail">
    <div class="avatar">C</div>
    <div class="rail-icon active"></div><div class="rail-icon"></div><div class="rail-icon"></div><div class="rail-icon"></div>
    <div class="rail-spacer"></div><div class="rail-icon small"></div>
  </div>
  <div class="list">
    <div class="list-top"><div class="logo">微信</div><div class="plus">＋</div></div>
    <div class="search">搜索</div>
    <div class="convo active"><div class="c-avatar g">群</div><div class="c-body"><div class="c-title"><b>产品讨论群 (8)</b><span>10:32</span></div><p>林夏：方案我下午发你</p></div></div>
    <div class="convo"><div class="c-avatar b">周</div><div class="c-body"><div class="c-title"><b>周屿</b><span>10:18</span></div><p>截图我整理好了，晚点看</p></div></div>
    <div class="convo"><div class="c-avatar y">设</div><div class="c-body"><div class="c-title"><b>设计评审小组</b><span>昨天</span></div><p>新的配色稿已上传</p></div></div>
    <div class="convo"><div class="c-avatar p">家</div><div class="c-body"><div class="c-title"><b>家人群</b><span>昨天</span></div><p>周末一起吃饭</p></div></div>
    <div class="convo"><div class="c-avatar r">文</div><div class="c-body"><div class="c-title"><b>文件传输助手</b><span>周一</span></div><p>[图片]</p></div></div>
  </div>
  <div class="chat">
    <div class="chat-head"><div><b>产品讨论群 (8)</b><span>昨天 下午 3:20</span></div><div class="head-actions"><span>语音通话</span><span>视频通话</span><span>···</span></div></div>
    <div class="messages">
      <div class="time">昨天 下午 3:20</div>
      <div class="msg left"><div class="m-avatar g">林</div><div class="bubble">新的截图整理工具，界面大概是这样。你们看看分类方式顺不顺手？</div></div>
      <div class="msg right"><div class="bubble green">相册目录放左边，拖拽过去就能整理，对吧？</div><div class="m-avatar b">我</div></div>
      <div class="msg left"><div class="m-avatar g">林</div><div class="bubble">对，文件不动，只是在软件里分组。原截图一直在桌面。</div></div>
      <div class="msg right"><div class="bubble green">方案我下午发你，先按这个方向做。</div><div class="m-avatar b">我</div></div>
      <div class="msg left"><div class="m-avatar y">周</div><div class="bubble">收到，我把测试截图也放进桌面，晚点一起验收。</div></div>
    </div>
    <div class="composer">
      <div class="tools"><span>表情</span><span>发送文件</span><span>截图</span><span>聊天记录</span><span class="tool-spacer"></span><span>语音消息</span></div>
      <div class="input">输入消息，按 Enter 发送</div>
      <div class="send">发送</div>
    </div>
  </div>
</div>
""",
        """
body{background:#e8e8e8;padding:22px}
.app{width:1396px;height:856px;background:#fff;border-radius:14px;overflow:hidden;display:flex;box-shadow:0 24px 70px rgba(0,0,0,.2)}
.rail{width:64px;background:#272727;display:flex;flex-direction:column;align-items:center;padding:24px 0;gap:20px}
.avatar{width:36px;height:36px;border-radius:9px;background:#95ec69;color:#1f5a1a;font-weight:700;display:flex;align-items:center;justify-content:center;margin-bottom:20px}
.rail-icon{width:24px;height:24px;border-radius:7px;background:#4a4a4a}.rail-icon.active{background:#95ec69}.rail-icon.small{width:18px;height:18px}.rail-spacer{flex:1}
.list{width:280px;background:#f7f7f7;border-right:1px solid #e4e4e4}
.list-top{height:68px;display:flex;align-items:center;justify-content:space-between;padding:0 20px}
.logo{font-size:20px;font-weight:700;color:#2d8f55}.plus{font-size:24px;color:#666}
.search{margin:0 14px 14px;height:34px;border-radius:6px;background:#e7e7e7;color:#8e8e8e;font-size:13px;display:flex;align-items:center;padding-left:12px}
.convo{display:flex;gap:11px;padding:13px 14px;align-items:center}.convo.active{background:#dedede}
.c-avatar,.m-avatar{flex:none;width:40px;height:40px;border-radius:7px;color:#fff;font-weight:700;display:flex;align-items:center;justify-content:center;font-size:15px}
.c-avatar.g,.m-avatar.g{background:#3d9b76}.c-avatar.b,.m-avatar.b{background:#4e7fc4}.c-avatar.y,.m-avatar.y{background:#c59343}.c-avatar.p{background:#b0729f}.c-avatar.r{background:#cb6a5a}
.c-body{flex:1;min-width:0}.c-title{display:flex;justify-content:space-between;align-items:center;font-size:14px}.c-title span{font-size:11px;color:#aaa;font-weight:400}.c-body p{margin:4px 0 0;font-size:12.5px;color:#999;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.chat{flex:1;background:#f5f5f5;display:flex;flex-direction:column}
.chat-head{height:68px;border-bottom:1px solid #e3e3e3;display:flex;align-items:center;justify-content:space-between;padding:0 26px}
.chat-head b{font-size:16px}.chat-head span{display:block;font-size:11px;color:#999;margin-top:4px}.chat-head>div:first-child span{margin-top:4px}
.head-actions{display:flex;gap:22px;font-size:12.5px;color:#555}.head-actions span{margin:0;font-size:12.5px;color:#555}
.messages{flex:1;padding:24px 42px;display:flex;flex-direction:column;gap:22px}.time{text-align:center;font-size:11px;color:#aaa}
.msg{display:flex;gap:10px;align-items:flex-start}.msg.right{justify-content:flex-end}.bubble{max-width:510px;background:#fff;border-radius:6px;padding:13px 15px;font-size:14px;line-height:1.55;box-shadow:0 1px 1px rgba(0,0,0,.04)}.bubble.green{background:#95ec69}
.composer{height:170px;border-top:1px solid #e1e1e1;background:#f9f9f9;margin:0 26px 22px;border-radius:0 0 8px 8px;position:relative;padding:0 2px}
.tools{height:40px;display:flex;align-items:center;gap:26px;font-size:12.5px;color:#555;padding:0 12px}.tool-spacer{flex:1}.input{font-size:13px;color:#a6a6a6;padding:12px 14px}.send{position:absolute;right:8px;bottom:8px;background:#07c160;color:white;font-size:13px;padding:6px 16px;border-radius:4px}
""",
    ),
)


# 2. Browser — search page.
add(
    "截屏2026-11-02 11.05.44.png",
    1440,
    900,
    page(
        """
<div class="chrome">
  <div class="window-bar"><div class="lights"><i></i><i></i><i></i></div><div class="tabs"><div class="tab active">SwiftUI 布局 · 搜索</div><div class="tab">新建标签页</div><div class="plus">＋</div></div></div>
  <div class="toolbar"><div class="nav">‹　›　⟳</div><div class="address"><span class="lock">●</span> https://www.google.com/search?q=swiftui+布局</div><div class="tools">无痕模式　　收藏夹　　历史记录　　⋯</div></div>
  <div class="bookmarks"><span>应用</span><span>github.com</span><span>developer.apple.com</span><span>知乎</span><span>哔哩哔哩</span><span>微博</span></div>
  <div class="content">
    <div class="google"><span class="g1">G</span><span class="g2">o</span><span class="g3">o</span><span class="g4">g</span><span class="g5">l</span><span class="g6">e</span></div>
    <div class="searchbar"><span class="mag">⌕</span><span>swiftui 布局 自适应 界面</span><span class="mic">●</span></div>
    <div class="tabsline"><span class="active">全部</span><span>图片</span><span>视频</span><span>新闻</span><span>地图</span><span>更多</span></div>
    <div class="results">
      <div class="result"><div class="site"><span class="fav a">A</span><div><b>Apple Developer</b><small>https://developer.apple.com › swiftui</small></div></div><h2>SwiftUI — 用声明式语法构建自适应界面</h2><p>SwiftUI 提供 VStack、HStack、Grid 与 LazyVGrid 等布局容器，让界面在不同窗口尺寸下自然排布。</p><div class="links"><span>文档</span><span>教程</span><span>示例</span></div></div>
      <div class="result"><div class="site"><span class="fav b">G</span><div><b>GitHub</b><small>https://github.com › apple › swiftui</small></div></div><h2>SwiftUI 布局指南：从 HStack 到 Grid</h2><p>用容器和 alignment 组织视图。了解布局优先级、frame 与理想尺寸，写出稳定的桌面界面。</p><div class="links"><span>github.com</span><span>讨论</span></div></div>
      <div class="result"><div class="site"><span class="fav c">知</span><div><b>知乎专栏</b><small>https://zhuanlan.zhihu.com › swiftui-layout</small></div></div><h2>SwiftUI 桌面端布局实践：网格、检查器与工具栏</h2><p>桌面应用的窗口更宽，也更常调整大小。本文总结侧边栏、内容区和检查器的协作方式。</p><div class="links"><span>阅读全文</span><span>收藏</span></div></div>
      <div class="result"><div class="site"><span class="fav d">B</span><div><b>bilibili</b><small>https://www.bilibili.com › video</small></div></div><h2>一小时学会 SwiftUI 自适应布局</h2><p>从 LazyVGrid 到 NavigationSplitView，配合实际案例演示窗口缩放时的表现。</p></div>
    </div>
  </div>
</div>
""",
        """
body{background:#eef0f3}
.chrome{width:100%;height:100%;background:#fff}
.window-bar{height:42px;background:#dfe2e7;display:flex;align-items:flex-end}
.lights{display:flex;gap:8px;padding:0 18px 13px}.lights i{width:12px;height:12px;border-radius:50%;background:#ff5f57}.lights i:nth-child(2){background:#febc2e}.lights i:nth-child(3){background:#28c840}
.tabs{display:flex;align-items:flex-end;flex:1;gap:4px}.tab{height:34px;padding:0 22px;display:flex;align-items:center;font-size:12px;background:#cfd4db;border-radius:9px 9px 0 0;min-width:200px;color:#4b5560}.tab.active{background:#fff;color:#222}.plus{width:34px;height:34px;display:flex;align-items:center;justify-content:center;font-size:20px;color:#6b7280}
.toolbar{height:46px;background:#fff;border-bottom:1px solid #e4e7ec;display:flex;align-items:center;padding:0 12px;gap:16px}
.nav{font-size:18px;color:#6b7280;letter-spacing:10px;white-space:nowrap}
.address{height:32px;flex:1;border-radius:17px;background:#f1f3f4;display:flex;align-items:center;gap:8px;padding:0 16px;font-size:13px;color:#4a5560}.lock{color:#5f9d78;font-size:10px}
.tools{font-size:12px;color:#4b5563;white-space:nowrap}
.bookmarks{height:36px;display:flex;align-items:center;gap:26px;padding:0 30px;font-size:12px;color:#4b5563;border-bottom:1px solid #edf0f2}
.content{padding:36px 132px;background:linear-gradient(#fff,#fbfcfd)}
.google{font-size:42px;font-weight:600;letter-spacing:-2px;margin-bottom:20px}.g1{color:#4285f4}.g2{color:#ea4335}.g3{color:#fbbc05}.g4{color:#4285f4}.g5{color:#34a853}.g6{color:#ea4335}
.searchbar{height:50px;border-radius:25px;border:1px solid #dfe1e5;box-shadow:0 2px 8px rgba(32,33,36,.1);max-width:710px;display:flex;align-items:center;gap:14px;padding:0 20px;font-size:16px;color:#303134}.mag{font-size:22px;color:#4285f4}.mic{margin-left:auto;color:#4285f4;font-size:13px}
.tabsline{display:flex;gap:28px;font-size:13px;color:#5f6368;padding:18px 0 10px 10px;border-bottom:1px solid #ebedef;max-width:760px}.tabsline .active{color:#1a73e8;border-bottom:2px solid #1a73e8;padding-bottom:8px}
.results{padding-top:8px;max-width:760px}.result{padding:19px 0}.site{display:flex;align-items:center;gap:10px;margin-bottom:7px}.fav{width:26px;height:26px;border-radius:50%;display:flex;align-items:center;justify-content:center;color:white;font-size:12px;font-weight:700}.fav.a{background:#2c6db8}.fav.b{background:#24292f}.fav.c{background:#1565c0}.fav.d{background:#fb7299}.site b{display:block;font-size:13px}.site small{display:block;color:#5f6368;font-size:11.5px;margin-top:2px}
.result h2{font-size:20px;color:#1a0dab;font-weight:500;margin:0 0 6px}.result p{margin:0;color:#4d5156;font-size:13.5px;line-height:1.6}.links{display:flex;gap:20px;color:#1a73e8;font-size:12.5px;margin-top:7px}
""",
    ),
)


# 3. Code — Swift editor and terminal.
code_rows = [
    ("import Foundation", "#d7ba7d"),
    ("import SwiftUI", "#d7ba7d"),
    ("import ShotShelfCore", "#d7ba7d"),
    ("", "#fff"),
    ("@MainActor", "#c586c0"),
    ("final class LibraryModel: ObservableObject {", "#4ec9b0"),
    ("    @Published var shots: [Shot] = []", "#9cdcfe"),
    ("    @Published var scope: SidebarScope = .all", "#9cdcfe"),
    ("    private let store: LocalLibraryStore", "#9cdcfe"),
    ("", "#fff"),
    ("    func rescan() {", "#dcdcaa"),
    ("        Task {", "#c586c0"),
    ("            let found = try await scanner.scanDesktop()", "#d4d4d4"),
    ("            self.shots = found.sorted { $0.modifiedAt > $1.modifiedAt }", "#d4d4d4"),
    ("            self.phase = .ready", "#d4d4d4"),
    ("        }", "#d4d4d4"),
    ("    }", "#d4d4d4"),
    ("", "#fff"),
    ("    func organize(_ ids: Set<String>, to album: UUID) {", "#dcdcaa"),
    ("        for id in ids { state.add(shotID: id, to: album) }", "#d4d4d4"),
    ("        save() // never touches the original files", "#6a9955"),
    ("    }", "#d4d4d4"),
    ("}", "#d4d4d4"),
]
code_html = "\n".join(
    f'<div class="code-row"><span class="ln">{i + 1:02d}</span><span style="color:{color}">{line.replace(" ", "&nbsp;") or " "}</span></div>'
    for i, (line, color) in enumerate(code_rows)
)
add(
    "截屏2026-11-03 09.14.02.png",
    1440,
    900,
    page(
        f"""
<div class="editor">
  <div class="titlebar"><div class="lights"><i></i><i></i><i></i></div><div class="project">ShotShelf — Sources / ShotShelf</div><div class="build">▶ Run　■ Stop</div></div>
  <div class="main">
    <div class="sidebar"><b>EXPLORER</b><div class="folder">▾ SHOTSHELF</div><div class="file">⌘ ShotShelfApp.swift</div><div class="file">◇ LibraryModel.swift <i>●</i></div><div class="file">◇ InspectorView.swift</div><div class="file">◇ SidebarView.swift</div><div class="file">◇ Theme.swift</div><div class="file">◇ ImageAnalyzer.swift</div><div class="file">◇ ThumbnailStore.swift</div><div class="folder">▸ SHOTSHELFCORE</div><div class="folder">▸ TESTS</div></div>
    <div class="code">
      <div class="tabs"><div class="tab active">◇ LibraryModel.swift</div><div class="tab">ImageAnalyzer.swift</div><div class="tab">Classifier.swift</div></div>
      <div class="breadcrumb">Sources › ShotShelf › LibraryModel.swift › LibraryModel › rescan()</div>
      <div class="code-body">{code_html}</div>
      <div class="terminal"><div class="term-head"><span class="on">TERMINAL</span><span>PROBLEMS</span><span>OUTPUT</span><span>DEBUG CONSOLE</span></div><div class="term-body"><div><span class="prompt">➜  screenshottidyup</span> swift build</div><div>Building for production...</div><div class="green">Build complete! (22.90s)</div><div><span class="prompt">➜  screenshottidyup</span> swift test</div><div>Executed 27 tests, with 0 failures</div></div></div>
    </div>
  </div>
  <div class="status"><span>main*</span><span>0 errors　0 warnings</span><span>Ln 15, Col 68　UTF-8　LF　Swift</span></div>
</div>
""",
        """
body{background:#1e1e1e;color:#d4d4d4}
.editor{display:flex;flex-direction:column;width:100%;height:100%;background:#1e1e1e}
.titlebar{height:38px;background:#323233;display:flex;align-items:center;padding:0 13px;gap:18px;font-size:12px;color:#c8c8c8}
.lights{display:flex;gap:8px}.lights i{width:12px;height:12px;border-radius:50%;background:#ff5f57}.lights i:nth-child(2){background:#febc2e}.lights i:nth-child(3){background:#28c840}
.project{flex:1;text-align:center}.build{color:#8ed0a1}
.main{display:flex;flex:1;min-height:0}.sidebar{width:220px;background:#252526;border-right:1px solid #2d2d2d;padding:16px 12px;font-size:12px;color:#c5c5c5}.sidebar b{color:#9a9a9a;font-size:10.5px;letter-spacing:1.5px}.folder{margin-top:18px;color:#a9a9a9}.file{padding:6px 0 6px 11px;color:#cfcfcf}.file i{color:#d7a45b;font-style:normal;float:right}
.code{flex:1;display:flex;flex-direction:column;min-width:0;background:#1e1e1e}.tabs{height:36px;background:#252526;display:flex;font-size:12px}.tab{padding:0 20px;display:flex;align-items:center;color:#9d9d9d;border-right:1px solid #1b1b1b}.tab.active{background:#1e1e1e;color:#e6e6e6;border-top:2px solid #3b8eea}
.breadcrumb{height:30px;display:flex;align-items:center;padding-left:22px;color:#8d8d8d;font-size:11px}
.code-body{padding:4px 0 0;font-family:"SF Mono",Menlo,Consolas,monospace;font-size:15px;line-height:1.72;flex:1;background:#1e1e1e}.code-row{display:flex;white-space:pre;padding:0 26px}.ln{width:48px;flex:none;color:#6c6c6c;font-size:12.5px;padding-top:2px}
.terminal{height:190px;border-top:1px solid #333;background:#181818}.term-head{height:34px;display:flex;gap:22px;align-items:center;padding:0 18px;font-size:10.5px;color:#8f8f8f;letter-spacing:.5px}.term-head .on{color:#e7e7e7;border-bottom:1px solid #3b8eea;height:34px;display:flex;align-items:center}.term-body{padding:2px 20px;font-family:"SF Mono",Menlo,monospace;font-size:13px;line-height:1.75;color:#c9c9c9}.prompt{color:#8ed0a1;margin-right:8px}.green{color:#7dd88a}
.status{height:24px;background:#007acc;color:#fff;display:flex;align-items:center;justify-content:space-between;padding:0 14px;font-size:11px}
""",
    ),
)


# 4. Work — weekly report document.
add(
    "截屏2026-11-03 14.20.33.png",
    1440,
    900,
    page(
        """
<div class="desk">
  <div class="toolbar"><div class="lights"><i></i><i></i><i></i></div><div class="doc-name">项目周报 · 桌面端效率工具</div><div class="tools"><span>100%</span><span>共享</span></div></div>
  <div class="ruler"></div>
  <div class="page">
    <div class="meta">内部资料 · 2026 年第 45 周</div>
    <h1>项目周报</h1>
    <div class="subtitle">桌面端效率工具 · 第 45 周</div>
    <div class="rule"></div>
    <h2>一、会议纪要</h2>
    <p>本周完成产品需求评审，确认第一版围绕“自动分类、相册浏览、拖拽整理”三个核心流程展开。设计稿已经同步，研发计划在下周三前交付可验收版本。</p>
    <div class="callout"><b>本周结论</b><span>截图只读，不移动桌面原文件；所有整理记录保存在本机资料库。</span></div>
    <h2>二、本周进展</h2>
    <table><thead><tr><th>事项</th><th>负责人</th><th>状态</th><th>备注</th></tr></thead><tbody>
      <tr><td>需求文档与交互流程</td><td>产品组</td><td><em>已完成</em></td><td>评审通过</td></tr>
      <tr><td>自动分类规则</td><td>研发组</td><td><em>进行中</em></td><td>补充中文关键词</td></tr>
      <tr><td>相册与拖拽原型</td><td>设计组</td><td><em>已完成</em></td><td>等待走查</td></tr>
      <tr><td>测试截图与验收清单</td><td>测试组</td><td><em>进行中</em></td><td>周五前完成</td></tr>
    </tbody></table>
    <h2>三、交付清单与风险</h2>
    <ul><li>交付文档：产品需求文档、交互说明、验收清单。</li><li>交付版本：本地可运行安装包，包含自动分类与手动整理能力。</li><li>风险：桌面权限首次授权可能失败，需要提供清晰指引和重新检查入口。</li></ul>
    <div class="footer"><span>编写：产品组</span><span>审核：项目负责人</span><span>第 1 页 / 共 2 页</span></div>
  </div>
</div>
""",
        """
body{background:#e6e2d9}
.desk{width:100%;height:100%;background:#dedad0}
.toolbar{height:42px;background:#f4f1eb;border-bottom:1px solid #d5d0c5;display:flex;align-items:center;padding:0 16px;gap:20px;font-size:12px;color:#4e554f}
.lights{display:flex;gap:8px}.lights i{width:12px;height:12px;border-radius:50%;background:#ff5f57}.lights i:nth-child(2){background:#febc2e}.lights i:nth-child(3){background:#28c840}
.doc-name{flex:1;text-align:center;font-weight:600}.tools{display:flex;gap:18px}
.ruler{height:22px;background:#f0ede6;border-bottom:1px solid #d5d0c5}
.page{width:790px;height:795px;margin:20px auto 0;background:#fffefa;padding:34px 60px 30px;box-shadow:0 10px 28px rgba(40,35,25,.15);position:relative;font-family:"Songti SC","STSong",serif}
.meta{font-family:-apple-system,"PingFang SC",sans-serif;font-size:10.5px;color:#8b8c85;letter-spacing:1px}.page h1{font-size:29px;margin:7px 0 5px;letter-spacing:2px}.subtitle{font-family:-apple-system,"PingFang SC",sans-serif;font-size:12px;color:#666b64}.rule{height:2px;background:#2a6d5d;margin:15px 0 13px}
.page h2{font-family:-apple-system,"PingFang SC",sans-serif;font-size:14px;margin:15px 0 7px;color:#214f45}.page p{font-size:12.5px;line-height:1.72;margin:0;text-align:justify;color:#30342f}
.callout{background:#edf4f0;border-radius:5px;padding:9px 12px;margin-top:10px;display:flex;gap:12px;font-family:-apple-system,"PingFang SC",sans-serif;font-size:11.5px;color:#2a554b}.callout b{color:#1e6a59;white-space:nowrap}
table{width:100%;border-collapse:collapse;font-family:-apple-system,"PingFang SC",sans-serif;font-size:11.5px;margin-top:4px}th{background:#eef3f0;text-align:left;color:#365d54;font-weight:600}th,td{padding:7px 8px;border-bottom:1px solid #dfe5e0}td em{font-style:normal;color:#1e7a61;background:#e3f2ec;padding:2px 7px;border-radius:9px;font-size:10.5px}
ul{margin:4px 0 0;padding-left:19px;font-size:12.5px;line-height:1.75;color:#30342f}.footer{position:absolute;left:60px;right:60px;bottom:23px;display:flex;justify-content:space-between;border-top:1px solid #e3ded4;padding-top:9px;font-family:-apple-system,"PingFang SC",sans-serif;font-size:10px;color:#8a8d85}
""",
    ),
)


# 5. Design — Figma-like canvas with a design system board.
add(
    "截屏2026-11-04 16.48.10.png",
    1440,
    900,
    page(
        """
<div class="fig">
  <div class="top"><div class="lights"><i></i><i></i><i></i></div><div class="logo">Figma</div><div class="doc">Design System · 配色与组件 <span>草稿</span></div><div class="right"><span>100%</span><span>分享</span><span>演示 ▶</span></div></div>
  <div class="body">
    <div class="layers"><b>Layers / 图层</b><div class="group">▾ 01 · 配色规范</div><div class="item active">色板 / Palette</div><div class="item">字体 / Typography</div><div class="group">▾ 02 · 基础组件</div><div class="item">按钮 / Button</div><div class="item">输入框 / Input</div><div class="item">卡片 / Card</div><div class="group">▾ 03 · 图标</div><div class="item">圆角 / Radius</div><div class="item">描边 / Stroke</div><div class="prop"><b>Design</b><span>画布</span><span>填充　#0B7A70</span><span>描边　1 px</span><span>圆角　12 px</span></div></div>
    <div class="canvas">
      <div class="board">
        <div class="board-head"><small>DESIGN SYSTEM / 01</small><h1>配色与组件灵感</h1><p>清晰、克制、有温度的原生产品语言</p></div>
        <div class="swatches"><div class="sw coral"><b>珊瑚</b><span>#CD7254</span></div><div class="sw teal"><b>松石</b><span>#0B7A70</span></div><div class="sw amber"><b>琥珀</b><span>#E8B55F</span></div><div class="sw purple"><b>鸢尾</b><span>#7B67C7</span></div><div class="sw pink"><b>山茶</b><span>#C65A8A</span></div></div>
        <div class="lower">
          <div class="type"><small>字体 / Typography</small><div class="big">标题 Aa</div><div class="mid">正文 Aa 13 pt</div><div class="tiny">说明文字 · 字号 11.5 pt · 描边 1 px</div></div>
          <div class="buttons"><small>组件 / Components</small><button class="primary">主要操作</button><button class="ghost">次要操作</button><div class="input">搜索或输入内容</div><div class="chips"><span>圆角</span><span>描边</span><span>渐变</span><span>字体</span></div></div>
          <div class="poster"><div class="orb one"></div><div class="orb two"></div><div class="poster-text">灵感<br>版式</div></div>
        </div>
      </div>
      <div class="cursor"><span class="pointer">▲</span><span class="tag">你</span></div>
    </div>
  </div>
</div>
""",
        """
body{background:#e7e3dc}
.fig{width:100%;height:100%;display:flex;flex-direction:column;background:#e7e3dc}.top{height:44px;background:#1f1f1f;color:#e7e7e7;display:flex;align-items:center;padding:0 14px;gap:20px;font-size:12px}.lights{display:flex;gap:8px}.lights i{width:12px;height:12px;border-radius:50%;background:#ff5f57}.lights i:nth-child(2){background:#febc2e}.lights i:nth-child(3){background:#28c840}.logo{font-weight:700;font-size:14px}.doc{flex:1;text-align:center}.doc span{background:#3a3a3a;border-radius:4px;padding:3px 8px;color:#aaa;font-size:10.5px;margin-left:8px}.right{display:flex;gap:20px;color:#c9c9c9}.right span:last-child{background:#0d99ff;color:white;padding:5px 12px;border-radius:5px;font-weight:600}
.body{display:flex;flex:1;min-height:0}.layers{width:236px;background:#fff;border-right:1px solid #dedbd5;padding:17px 12px;font-size:11.5px;color:#5e625f}.layers b{font-size:12px;color:#242424}.group{margin-top:18px;font-weight:600;color:#383b39}.item{padding:6px 0 6px 14px;color:#6e726f}.item.active{color:#0d75c7;font-weight:600}.prop{margin-top:28px;border-top:1px solid #ece9e4;padding-top:15px;display:flex;flex-direction:column;gap:10px;color:#727672}.prop b{color:#242424}.prop span{display:block;background:#f6f4f0;border-radius:4px;padding:6px 8px}
.canvas{flex:1;position:relative;overflow:hidden;background:radial-gradient(circle at 1px 1px,#cfcac1 1px,transparent 0) 0 0/22px 22px,#e7e3dc}
.board{position:absolute;left:74px;top:46px;width:1006px;height:764px;background:#f7f3eb;border-radius:4px;box-shadow:0 6px 24px rgba(52,44,32,.16);padding:42px 46px}
.board-head small,.type small,.buttons small{font-size:10px;letter-spacing:2px;color:#897f70}.board-head h1{font-size:36px;margin:9px 0 6px;letter-spacing:-.5px;color:#17251f}.board-head p{margin:0;color:#6f766f;font-size:13px}
.swatches{display:flex;gap:14px;margin-top:30px}.sw{flex:1;height:148px;border-radius:13px;padding:15px;display:flex;flex-direction:column;justify-content:flex-end;color:#fff}.sw b{font-size:14px}.sw span{font-size:10.5px;opacity:.75;margin-top:3px}.sw.coral{background:#cd7254}.sw.teal{background:#0b7a70}.sw.amber{background:#e8b55f;color:#453916}.sw.purple{background:#7b67c7}.sw.pink{background:#c65a8a}
.lower{display:flex;gap:20px;margin-top:24px;height:388px}.type{width:300px;padding:22px;background:#fffdf8;border-radius:13px;border:1px solid #e3dccf}.big{font-size:45px;font-weight:700;letter-spacing:-2px;margin-top:20px}.mid{font-size:20px;margin-top:8px}.tiny{font-size:11.5px;color:#777c76;margin-top:6px;line-height:1.6}.type .tiny{margin-top:30px}
.buttons{width:270px;padding:22px;background:#173f38;border-radius:13px;display:flex;flex-direction:column;align-items:flex-start;gap:13px}.buttons small{color:#9cc5b7}.buttons button{border:0;border-radius:9px;padding:11px 22px;font-size:12.5px;font-weight:600}.primary{background:#f4f1e9;color:#173f38}.ghost{background:transparent;color:#d1e5dc;border:1px solid #537a6e!important}.input{width:100%;background:#224a42;border:1px solid #426c61;border-radius:8px;padding:10px 12px;color:#9ebbb0;font-size:11.5px}.chips{display:flex;flex-wrap:wrap;gap:7px;margin-top:4px}.chips span{font-size:10.5px;background:#28554c;color:#b9d8ce;padding:4px 10px;border-radius:14px}
.poster{flex:1;border-radius:13px;position:relative;overflow:hidden;background:linear-gradient(140deg,#d36b92,#e9b35d 44%,#6c8ed8)}.orb{position:absolute;border-radius:50%}.orb.one{width:190px;height:190px;background:#f9e7ba;left:-46px;top:-58px;opacity:.92}.orb.two{width:220px;height:220px;background:#0b7a70;right:-80px;bottom:-85px;opacity:.95}.poster-text{position:absolute;left:26px;bottom:28px;color:#fff;font-size:42px;font-weight:700;line-height:1.1;letter-spacing:2px;text-shadow:0 2px 18px rgba(0,0,0,.14)}
.cursor{position:absolute;left:1042px;top:684px;color:#0d99ff;font-size:24px}.tag{background:#0d99ff;color:white;font-size:10.5px;border-radius:3px;padding:4px 8px;margin-left:-4px}
""",
    ),
)


# 6. Life — map and route.
add(
    "截屏2026-11-05 08.50.21.png",
    1440,
    900,
    page(
        """
<div class="mapapp">
  <div class="panel">
    <div class="brand">高德地图</div>
    <div class="search"><span>⌕</span><span>搜索地点、公交、地铁</span></div>
    <div class="tabs"><b>路线</b><span>附近</span><span>打车</span><span>收藏</span></div>
    <div class="route-card">
      <div class="field"><i class="start"></i><div><small>起点</small><b>我的位置 · 望江路</b></div></div>
      <div class="dash"></div>
      <div class="field"><i class="end"></i><div><small>终点</small><b>滨江艺术中心</b></div></div>
      <div class="mode"><span class="on">驾车</span><span>公交</span><span>骑行</span><span>步行</span></div>
    </div>
    <div class="result"><div><b>预计 18 分钟到达</b><span>全程 7.2 公里 · 红绿灯 6 个</span></div><em>推荐</em></div>
    <div class="result"><div><b>打车 · 预计 26 元</b><span>约 16 分钟，等待 3 分钟</span></div><em>较快</em></div>
    <div class="result"><div><b>公交 · 42 分钟</b><span>地铁 2 号线 → 步行 600 米</span></div></div>
    <button class="go">开始导航</button>
    <div class="weather"><span>今天 18°</span><span>多云 · 空气优</span></div>
  </div>
  <div class="map">
    <svg width="100%" height="100%" viewBox="0 0 1070 860" preserveAspectRatio="xMidYMid slice">
      <rect width="1070" height="860" fill="#e8efe3"/>
      <path d="M-20 210 C180 150 260 240 430 180 S730 60 1090 140" stroke="#b8d7e6" stroke-width="66" fill="none"/>
      <path d="M630 -20 C600 190 690 310 640 520 S730 770 690 880" stroke="#b8d7e6" stroke-width="46" fill="none"/>
      <path d="M-20 650 C200 580 380 660 520 610 S820 480 1090 560" stroke="#f7e7bd" stroke-width="28" fill="none"/>
      <path d="M170 0 L250 860 M440 0 L390 860 M790 0 L840 860 M0 330 L1070 280 M0 510 L1070 450 M0 740 L1070 700" stroke="#fffdf7" stroke-width="18" fill="none"/>
      <path d="M270 0 L360 860 M520 0 L490 860 M950 0 L980 860 M0 130 L1070 200" stroke="#fffdf7" stroke-width="8" fill="none"/>
      <path d="M270 510 C420 490 480 430 640 420 S820 370 920 300" stroke="#1d9a84" stroke-width="13" stroke-linecap="round" fill="none"/>
      <path d="M270 510 C420 490 480 430 640 420 S820 370 920 300" stroke="#eafff9" stroke-width="5" stroke-linecap="round" fill="none"/>
      <rect x="48" y="56" width="210" height="132" rx="18" fill="#cfe2c1"/><rect x="680" y="560" width="260" height="180" rx="22" fill="#c4dcb1"/><rect x="900" y="90" width="145" height="160" rx="20" fill="#d4e5c8"/>
      <circle cx="275" cy="510" r="15" fill="#1d9a84" stroke="white" stroke-width="6"/><circle cx="920" cy="300" r="17" fill="#e8674d" stroke="white" stroke-width="6"/>
      <g fill="#ffffff" opacity=".9"><rect x="350" y="62" width="44" height="30" rx="5"/><rect x="404" y="62" width="30" height="30" rx="5"/><rect x="760" y="260" width="46" height="34" rx="5"/><rect x="816" y="260" width="32" height="34" rx="5"/><rect x="100" y="370" width="50" height="32" rx="5"/><rect x="160" y="370" width="42" height="32" rx="5"/><rect x="556" y="610" width="48" height="40" rx="5"/><rect x="610" y="610" width="32" height="40" rx="5"/></g>
      <g fill="#789178" font-size="13" font-family="-apple-system,PingFang SC,sans-serif"><text x="72" y="130">城市公园</text><text x="720" y="650">江滨绿地</text><text x="352" y="456" fill="#fff">望江路</text><text x="650" y="402" fill="#fff">滨江大道</text></g>
    </svg>
    <div class="zoom"><span>＋</span><span>－</span><span>◎</span></div>
    <div class="legend"><i></i><span>实时路况</span><b>畅通</b></div>
  </div>
</div>
""",
        """
body{background:#dfe5df}
.mapapp{width:100%;height:100%;display:flex;background:#f8f7f2}.panel{width:390px;height:100%;padding:28px 28px 22px;background:#fff;box-shadow:8px 0 34px rgba(45,66,53,.14);z-index:2}
.brand{font-size:22px;font-weight:800;color:#1b9b83;letter-spacing:1px}.search{margin-top:20px;height:44px;border-radius:22px;background:#f1f4f1;display:flex;align-items:center;gap:9px;padding:0 17px;color:#929b94;font-size:13px}.search span:first-child{font-size:19px}
.tabs{display:flex;justify-content:space-between;margin:22px 3px 14px;font-size:14px;color:#8d948e}.tabs b{color:#1a8a76;position:relative}.tabs b:after{content:"";position:absolute;left:0;right:0;bottom:-9px;height:3px;border-radius:2px;background:#1a8a76}
.route-card{border-radius:15px;background:#f7f9f6;padding:19px 18px 15px;border:1px solid #e5eae4}.field{display:flex;gap:12px;align-items:center}.field i{width:10px;height:10px;border-radius:50%;flex:none}.field .start{background:#2c9c84}.field .end{background:#e96b51}.field small{display:block;font-size:10.5px;color:#9ba39c}.field b{font-size:13px}.dash{width:1px;height:17px;margin-left:4.5px;border-left:1px dashed #b8c1b9}
.mode{display:flex;gap:8px;margin-top:16px;border-top:1px solid #e3e9e2;padding-top:13px}.mode span{font-size:12px;color:#7c857f;padding:5px 12px;border-radius:14px}.mode .on{background:#dff2ec;color:#127b69;font-weight:600}
.result{display:flex;align-items:center;justify-content:space-between;padding:15px 3px;border-bottom:1px solid #eef1ed}.result b{display:block;font-size:13.5px}.result span{display:block;font-size:11px;color:#8b938d;margin-top:4px}.result em{font-style:normal;font-size:10.5px;color:#16836f;background:#e4f3ee;border-radius:10px;padding:4px 8px}
.go{width:100%;height:44px;margin-top:19px;border:0;border-radius:12px;background:#179c83;color:#fff;font-size:14px;font-weight:700;letter-spacing:1px}.weather{display:flex;justify-content:space-between;font-size:11.5px;color:#8b938d;margin-top:16px}
.map{flex:1;position:relative;overflow:hidden}.zoom{position:absolute;right:26px;bottom:68px;background:#fff;border-radius:10px;box-shadow:0 3px 14px rgba(20,50,35,.18);display:flex;flex-direction:column;font-size:18px;color:#566a60}.zoom span{width:38px;height:38px;display:flex;align-items:center;justify-content:center;border-bottom:1px solid #edf0ed}.zoom span:last-child{border:0}
.legend{position:absolute;left:26px;bottom:24px;display:flex;align-items:center;gap:8px;background:#fff;border-radius:16px;padding:8px 14px;font-size:11px;color:#67746c;box-shadow:0 3px 14px rgba(20,50,35,.14)}.legend i{width:20px;height:5px;border-radius:3px;background:linear-gradient(90deg,#1fa588,#f2ba4e,#e3614d)}.legend b{color:#1c8b75;margin-left:4px}
""",
    ),
)


# 7. Life — food order / payment.
add(
    "截屏2026-11-05 15.12.09.png",
    1440,
    900,
    page(
        """
<div class="desk">
  <div class="phone">
    <div class="status"><span>15:12</span><span>5G　82%</span></div>
    <div class="header"><span class="back">‹</span><b>订单详情</b><span>···</span></div>
    <div class="success"><div class="check">✓</div><h1>支付成功</h1><p>美团外卖 · 预计 15:38 送达</p></div>
    <div class="card store"><div class="logo">餐</div><div class="s-info"><b>山野小馆 · 滨江店</b><span>配送中 · 骑手距你 1.2 km</span></div><em>查看进度</em></div>
    <div class="card items"><div class="item"><span>招牌牛肉饭 × 1</span><b>¥32.00</b></div><div class="item"><span>冰柠檬茶 × 1</span><b>¥8.00</b></div><div class="item"><span>餐盒费</span><b>¥2.00</b></div><div class="item"><span>配送费</span><b>¥4.50</b></div><div class="item"><span>红包</span><b class="minus">-¥9.70</b></div><div class="total"><span>实付</span><b>¥36.80</b></div></div>
    <div class="card addr"><small>收货地址</small><b>望江路 88 号 · 3 栋 1202</b><span>李女士　138****6621</span><em>修改</em></div>
    <div class="card service"><span>配送服务</span><span>准时宝</span><span>发票</span><span>客服</span></div>
    <div class="bottom"><button>再来一单</button><button class="outline">联系商家</button></div>
  </div>
  <div class="side"><div class="tag">今日推荐</div><h2>午餐，也要好好吃。</h2><p>下单时间 15:12 · 支付方式 余额</p><div class="box"><b>¥36.80</b><span>已完成支付</span></div></div>
</div>
""",
        """
body{background:#f7e9bd}
.desk{width:100%;height:100%;display:flex;align-items:center;justify-content:center;gap:76px;background:radial-gradient(circle at 80% 20%,#fff4cf,transparent 36%),linear-gradient(135deg,#fbe6a8,#f5d68b)}
.phone{width:520px;height:840px;background:#fbf9f3;border-radius:46px;box-shadow:0 32px 70px rgba(114,82,19,.25);overflow:hidden;border:9px solid #26231e;position:relative}
.status{height:34px;display:flex;align-items:center;justify-content:space-between;padding:0 28px;font-size:11px;font-weight:600}.header{height:46px;display:flex;align-items:center;justify-content:space-between;padding:0 22px;font-size:16px}.back{font-size:30px;font-weight:300}.header b{font-size:15px}.header span:last-child{letter-spacing:2px}
.success{text-align:center;padding:12px 0 15px}.check{width:42px;height:42px;margin:0 auto 6px;border-radius:50%;background:#1e9b83;color:#fff;font-size:22px;font-weight:700;display:flex;align-items:center;justify-content:center}.success h1{margin:0;font-size:22px}.success p{margin:5px 0 0;color:#8a8e88;font-size:12px}
.card{background:#fff;border-radius:15px;margin:0 18px 11px;padding:15px 16px;box-shadow:0 3px 12px rgba(100,82,34,.07)}
.store{display:flex;align-items:center;gap:11px}.logo{width:40px;height:40px;border-radius:10px;background:#f5d36d;display:flex;align-items:center;justify-content:center;font-weight:700;color:#54400e}.s-info{flex:1}.s-info b{display:block;font-size:13px}.s-info span{font-size:10.5px;color:#8a8e88}.store em{font-style:normal;font-size:10.5px;color:#1b8d78}
.item{display:flex;justify-content:space-between;font-size:12px;padding:6px 0;color:#535a55}.item b{font-weight:500}.minus{color:#d76143}.total{display:flex;justify-content:space-between;border-top:1px solid #efece5;margin-top:8px;padding-top:11px}.total b{font-size:20px;color:#e15e3d}
.addr{position:relative}.addr small{display:block;font-size:10.5px;color:#9a9d96;margin-bottom:7px}.addr b{display:block;font-size:13px}.addr span{display:block;font-size:11px;color:#7c837d;margin-top:5px}.addr em{position:absolute;right:16px;bottom:17px;font-style:normal;font-size:11px;color:#1b8d78}
.service{display:flex;justify-content:space-between;font-size:11px;color:#6f7770}.bottom{display:flex;gap:10px;padding:3px 18px}.bottom button{flex:1;height:38px;border:0;border-radius:19px;background:#f1b84c;font-weight:700;font-size:12px}.bottom .outline{background:transparent;border:1px solid #d7d8d2}
.side{width:390px}.side .tag{display:inline-block;background:#1e463d;color:#f9eac0;border-radius:15px;padding:5px 13px;font-size:11px}.side h2{font-size:40px;line-height:1.25;margin:18px 0 12px;color:#243b33}.side p{font-size:13px;color:#6e6a59}.side .box{margin-top:32px;background:#fff9e8;border-radius:18px;padding:24px 26px;display:flex;align-items:baseline;gap:14px}.side .box b{font-size:37px;color:#d85f3f}.side .box span{font-size:12px;color:#8e8265}
""",
    ),
)


# 8. Design — abstract colour composition (no words, tests colour signal).
add(
    "截屏2026-11-06 19.03.55.png",
    1440,
    900,
    page(
        """
<div class="art">
  <div class="shape teal"></div><div class="shape coral"></div><div class="shape yellow"></div><div class="shape purple"></div><div class="shape pink"></div>
  <div class="bigcircle"></div><div class="arc"></div><div class="bar a"></div><div class="bar b"></div><div class="dots"><i></i><i></i><i></i><i></i><i></i><i></i></div>
</div>
""",
        """
body{background:#f2eee4}
.art{position:relative;width:100%;height:100%;overflow:hidden;background:linear-gradient(135deg,#f3eee0 0%,#f7f2e8 60%,#e8efe9 100%)}
.shape{position:absolute;border-radius:26px}.teal{left:78px;top:94px;width:560px;height:356px;background:#0b7a70;transform:rotate(-4deg)}.coral{right:104px;top:120px;width:330px;height:430px;border-radius:165px;background:#d85f4d;transform:rotate(9deg)}.yellow{left:170px;bottom:78px;width:470px;height:250px;border-radius:130px 28px 130px 28px;background:#edbc4f;transform:rotate(-8deg)}.purple{right:206px;bottom:132px;width:310px;height:290px;border-radius:40px;background:#7163c5;transform:rotate(18deg)}.pink{right:56px;bottom:72px;width:160px;height:160px;border-radius:50%;background:#d26a99}
.bigcircle{position:absolute;left:456px;top:266px;width:430px;height:430px;border-radius:50%;background:#f9f4e9;box-shadow:0 30px 80px rgba(57,45,30,.14)}.arc{position:absolute;left:520px;top:332px;width:294px;height:294px;border-radius:50%;border:46px solid #0b7a70;border-right-color:#e8b55f;border-bottom-color:#d26a99;transform:rotate(-24deg)}
.bar{position:absolute;border-radius:20px;background:#173f38;transform:rotate(-26deg)}.bar.a{left:108px;top:482px;width:236px;height:34px}.bar.b{left:128px;top:536px;width:150px;height:26px;background:#d85f4d}
.dots{position:absolute;right:530px;top:100px;display:flex;gap:12px}.dots i{width:22px;height:22px;border-radius:50%;background:#0b7a70}.dots i:nth-child(2){background:#e8b55f}.dots i:nth-child(3){background:#d85f4d}.dots i:nth-child(4){background:#7163c5}.dots i:nth-child(5){background:#d26a99}.dots i:nth-child(6){background:#173f38}
""",
    ),
)


# 9. Ambiguous note (should land in 待整理).
add(
    "截屏2026-11-07 21.30.27.png",
    1440,
    900,
    page(
        """
<div class="notes">
  <div class="sidebar"><b>备忘录</b><div class="search">搜索</div><div class="folder">▾ 我的备忘录</div><div class="note active"><b>周六小事</b><span>明天记得带伞</span></div><div class="note"><b>读书摘录</b><span>慢一点，也没关系</span></div></div>
  <div class="editor"><div class="top"><span>‹</span><span>···</span></div><div class="paper"><small>2026年11月7日 21:30</small><h1>周六小事</h1><p>明天记得带伞</p><p>牛奶</p><p>周六下午散步</p><p>给绿植浇水</p><p>把书还给楼下的朋友</p></div></div>
</div>
""",
        """
body{background:#f6f1da}
.notes{display:flex;width:100%;height:100%;background:#fbf7e8}.sidebar{width:300px;padding:24px 20px;background:#f1ead0;border-right:1px solid #e0d8be;font-size:12px;color:#6d6855}.sidebar b{font-size:20px;color:#4b4738}.search{height:30px;background:#e7dfc3;border-radius:7px;padding:7px 10px;margin:22px 0 16px;color:#989079}.folder{font-weight:600;margin-bottom:10px}.note{padding:12px 11px;border-radius:8px;margin-bottom:6px}.note.active{background:#fffdf2}.note b{display:block;font-size:12.5px;color:#474333}.note span{display:block;font-size:10.5px;color:#95907a;margin-top:4px}
.editor{flex:1;display:flex;flex-direction:column}.editor .top{height:48px;display:flex;justify-content:space-between;padding:0 28px;color:#8f876f;font-size:17px}.paper{width:760px;padding:52px 70px;margin:0 auto}.paper small{font-size:11px;color:#9c947d}.paper h1{font-size:27px;margin:10px 0 26px;color:#3c392b}.paper p{font-size:19px;line-height:1.9;color:#474331;margin:0 0 11px}
""",
    ),
)


# 10. Chat — Slack-style workspace.
add(
    "截屏2026-11-08 13.40.00.png",
    1440,
    900,
    page(
        """
<div class="slack">
  <div class="rail"><div class="ws active">S</div><div class="ws">D</div><div class="ws">P</div><div class="ws">+</div></div>
  <div class="channels"><div class="team">slack <span>⌄</span></div><small>频道</small><b># 设计评审</b><span># 产品讨论</span><span># 每日同步</span><span># 随机闲聊</span><small>私信</small><span>林夏</span><span>周屿</span><span>小满</span><span>文件与链接</span><div class="me"><i></i><span>在线</span></div></div>
  <div class="main">
    <div class="head"><b># 设计评审</b><span>关于界面、流程和体验的讨论</span><div class="head-right">8 位成员　⌕　···</div></div>
    <div class="thread">
      <div class="day">今天</div>
      <div class="post"><div class="ava coral">林</div><div><div class="who"><b>林夏</b><span>13:28</span></div><p>第一版相册界面的设计稿放上来了。左侧是智能相册，中间每个截图都保留完整画面，右侧检查器只放和当前截图有关的信息。</p><div class="attach"><div class="thumb"></div><div><b>相册界面 · 第一版</b><span>Figma 设计稿 · 已更新</span></div></div></div></div>
      <div class="post"><div class="ava teal">周</div><div><div class="who"><b>周屿</b><span>13:31</span></div><p>拖拽到左侧相册时会有什么反馈？最好让目标相册明显亮起来，放下之后数量也马上变。</p></div></div>
      <div class="post"><div class="ava purple">我</div><div><div class="who"><b>小满</b><span>13:34</span></div><p>已经加上了。拖拽经过相册时会变成暖色纸签，放下后提示“已归入”并更新数量，原文件不会移动。</p><div class="reaction">✓ 2　　♥ 3</div></div></div>
      <div class="post"><div class="ava coral">林</div><div><div class="who"><b>林夏</b><span>13:36</span></div><p>很好。把第一版标记为待走查，我下午发到群里。</p></div></div>
    </div>
    <div class="composer"><div class="tools"><span>B</span><span>I</span><span>链接</span><span>列表</span><span>代码</span></div><div class="placeholder">发送消息到 # 设计评审</div><div class="send">发送</div></div>
  </div>
</div>
""",
        """
body{background:#e9e4f2}
.slack{display:flex;width:100%;height:100%;background:#fff}.rail{width:66px;background:#2e1f46;padding:18px 0;display:flex;flex-direction:column;align-items:center;gap:15px}.ws{width:36px;height:36px;border-radius:10px;background:#513b72;color:#d9c9ef;font-weight:700;font-size:13px;display:flex;align-items:center;justify-content:center}.ws.active{background:#e8d6ff;color:#44216f}
.channels{width:260px;background:#3d2b56;color:#cfc0e2;padding:20px 12px;font-size:13px}.team{font-size:18px;font-weight:700;color:#fff;margin:0 8px 22px}.team span{font-size:12px;margin-left:4px}.channels small{display:block;font-size:10.5px;letter-spacing:1px;color:#9d8bb3;margin:20px 8px 7px}.channels>span,.channels>b{display:block;padding:7px 10px;border-radius:6px;font-weight:400}.channels>b{background:#5a3f80;color:#fff;font-weight:600}.me{position:absolute;left:82px;bottom:22px;font-size:11px;color:#bca9d1;display:flex;align-items:center;gap:7px}.me i{width:8px;height:8px;border-radius:50%;background:#49c592}
.main{flex:1;display:flex;flex-direction:column;min-width:0;background:#fff}.head{height:74px;border-bottom:1px solid #eee8f3;display:flex;align-items:center;gap:14px;padding:0 28px}.head b{font-size:17px}.head>span{font-size:12px;color:#8c8891;border-left:1px solid #e1dce6;padding-left:14px}.head-right{margin-left:auto;font-size:12px;color:#77727e}
.thread{flex:1;padding:18px 36px;overflow:hidden}.day{text-align:center;font-size:11px;color:#96919b;margin-bottom:14px}.post{display:flex;gap:12px;padding:11px 0}.ava{width:38px;height:38px;border-radius:9px;flex:none;display:flex;align-items:center;justify-content:center;color:#fff;font-size:13px;font-weight:700}.ava.coral{background:#cf6a56}.ava.teal{background:#1f8a78}.ava.purple{background:#735bb1}.who{display:flex;align-items:baseline;gap:8px}.who b{font-size:13.5px}.who span{font-size:10.5px;color:#99949d}.post p{margin:4px 0 0;font-size:13.5px;line-height:1.6;color:#3d3a40;max-width:880px}
.attach{margin-top:10px;display:flex;gap:11px;align-items:center;border:1px solid #e8e2ee;border-radius:8px;padding:9px;width:330px}.thumb{width:62px;height:42px;border-radius:5px;background:linear-gradient(135deg,#173f38 0 22%,#f4f1e9 22% 100%)}.attach b{display:block;font-size:11.5px}.attach span{font-size:10px;color:#98939d}.reaction{margin-top:9px;font-size:11px;color:#766f81;display:inline-block;background:#f4eff8;border-radius:6px;padding:4px 9px}
.composer{margin:0 36px 24px;border:1px solid #d8d0e0;border-radius:9px;box-shadow:0 2px 7px rgba(48,34,65,.08);overflow:hidden}.tools{display:flex;gap:19px;padding:9px 14px;border-bottom:1px solid #ece6f0;font-size:11px;color:#807989;background:#fcfafe}.placeholder{padding:18px 14px 24px;font-size:13px;color:#aaa4af}.send{margin:0 10px 10px auto;background:#4a154b;color:#fff;border-radius:5px;width:60px;text-align:center;padding:7px;font-size:12px;font-weight:600}
""",
    ),
)


# 11. Work — spreadsheet budget.
rows = [
    ("市场推广", "¥128,000", "¥96,400", "75.3%", "进行中"),
    ("产品研发", "¥260,000", "¥213,500", "82.1%", "正常"),
    ("差旅与活动", "¥64,000", "¥51,200", "80.0%", "正常"),
    ("外包与顾问", "¥42,000", "¥18,600", "44.3%", "待审批"),
    ("办公与软件", "¥36,000", "¥27,900", "77.5%", "正常"),
    ("培训与招聘", "¥28,000", "¥12,400", "44.3%", "待审批"),
    ("其他费用", "¥18,000", "¥9,600", "53.3%", "正常"),
]
rows_html = "\n".join(
    f'<tr><td class="name">{name}</td><td>{budget}</td><td>{spent}</td><td><div class="progress"><i style="width:{pct}"></i></div><span>{pct}</span></td><td><em class="{status}">{status}</em></td></tr>'
    for name, budget, spent, pct, status in rows
)
add(
    "截屏2026-11-09 17.22.41.png",
    1440,
    900,
    page(
        f"""
<div class="sheet">
  <div class="top"><div class="lights"><i></i><i></i><i></i></div><div class="file">Q4 预算表 · 项目费用</div><div class="tools"><span>＋</span><span>↶</span><span>↷</span><span>共享</span></div></div>
  <div class="formula"><span>fx</span><span>SUM(已使用) / SUM(预算)</span></div>
  <div class="grid">
    <table>
      <thead><tr><th class="corner"></th><th>A · 预算科目</th><th>B · 预算金额</th><th>C · 已使用</th><th>D · 执行进度</th><th>E · 审批状态</th></tr></thead>
      <tbody>{rows_html}
        <tr class="sum"><td class="name">合计</td><td>¥576,000</td><td>¥429,600</td><td><div class="progress"><i style="width:74.6%"></i></div><span>74.6%</span></td><td><em class="正常">已汇总</em></td></tr>
      </tbody>
    </table>
  </div>
  <div class="side"><div class="side-title">预算执行概览</div><div class="big">74.6%</div><div class="cap">本季度预算已使用</div><div class="metrics"><div><span>预算总额</span><b>¥576,000</b></div><div><span>剩余可用</span><b>¥146,400</b></div><div><span>待审批事项</span><b>2 项</b></div></div><div class="todo"><b>审批提醒</b><p>外包与顾问、培训与招聘两项费用等待负责人审批。</p><span>查看审批流程 →</span></div></div>
  <div class="bottom"><span>概览</span><span class="active">预算明细</span><span>审批流程</span><span>附件</span></div>
</div>
""",
        """
body{background:#eef1ee}
.sheet{width:100%;height:100%;display:flex;flex-direction:column;background:#fff;position:relative}.top{height:44px;background:#f7f8f6;border-bottom:1px solid #dde3de;display:flex;align-items:center;padding:0 15px;gap:18px;font-size:12px;color:#4b5a52}.lights{display:flex;gap:8px}.lights i{width:12px;height:12px;border-radius:50%;background:#ff5f57}.lights i:nth-child(2){background:#febc2e}.lights i:nth-child(3){background:#28c840}.file{flex:1;text-align:center;font-weight:600}.tools{display:flex;gap:19px;color:#286e59}
.formula{height:38px;display:flex;align-items:center;gap:14px;padding:0 20px;border-bottom:1px solid #e0e6e1;font-size:12px;color:#5d6f65}.formula span:first-child{font-family:Georgia,serif;font-style:italic;color:#1e8b6d}
.grid{position:absolute;left:0;top:82px;right:308px;bottom:38px;overflow:hidden}.sheet table{width:100%;border-collapse:collapse;font-size:12px;table-layout:fixed}th{height:34px;background:#f2f6f3;border:1px solid #dfe7e1;color:#527062;font-weight:500;text-align:left;padding:0 13px;font-size:11px}th:first-child{width:46px;background:#e8f3ee;color:#20826c;text-align:center}td{height:52px;border:1px solid #e5ebe6;padding:0 13px;color:#3b4a42}td.name{font-weight:600}.corner{background:#d9eee6!important}tr:nth-child(even) td{background:#fbfcfb}.progress{display:inline-block;width:72px;height:5px;border-radius:3px;background:#e2ece6;vertical-align:middle;margin-right:8px;overflow:hidden}.progress i{display:block;height:100%;background:#1b9c81;border-radius:3px}td em{font-style:normal;font-size:10.5px;border-radius:10px;padding:3px 9px}.正常,.进行中,.已汇总{background:#e1f2eb;color:#197d67}.待审批{background:#fbefd5;color:#9a6a13}.sum td{background:#eef8f3!important;font-weight:700;border-top:2px solid #a9d6c7}
.side{position:absolute;right:0;top:82px;width:308px;bottom:38px;border-left:1px solid #dfe6e0;padding:28px 26px;background:#fbfcfa}.side-title{font-size:12px;font-weight:600;color:#607168}.big{font-size:46px;font-weight:700;color:#1a826c;margin-top:17px;letter-spacing:-1px}.cap{font-size:11.5px;color:#8a9790;margin-top:2px}.metrics{margin-top:24px;border-top:1px solid #e2e9e4}.metrics div{display:flex;justify-content:space-between;padding:13px 0;border-bottom:1px solid #e8ede9;font-size:11.5px}.metrics span{color:#7d8b83}.metrics b{font-weight:600}.todo{margin-top:24px;background:#f7f1e2;border-radius:10px;padding:15px;font-size:11.5px;line-height:1.6}.todo b{color:#75602e}.todo p{margin:5px 0 9px;color:#786e55}.todo span{color:#1a836e;font-weight:600}
.bottom{position:absolute;left:0;right:0;bottom:0;height:38px;background:#f5f7f5;border-top:1px solid #dde4de;display:flex;align-items:center;gap:32px;padding:0 24px;font-size:11.5px;color:#7e8b84}.bottom .active{color:#177e69;font-weight:600;border-bottom:2px solid #1b927a;height:38px;display:flex;align-items:center}
""",
    ),
)


def main() -> None:
    if not Path(CHROME).exists():
        raise SystemExit(f"Chrome was not found at {CHROME}")
    if OUT.exists():
        shutil.rmtree(OUT)
    if HTML_DIR.exists():
        shutil.rmtree(HTML_DIR)
    OUT.mkdir(parents=True)
    HTML_DIR.mkdir(parents=True)
    profile = ROOT / ".chrome-profile"
    profile.mkdir(exist_ok=True)

    for name, width, height, html in FIXTURES:
        html_path = HTML_DIR / (Path(name).stem + ".html")
        html_path.write_text(html, encoding="utf-8")
        output = OUT / name
        command = [
            CHROME,
            "--headless=new",
            "--no-sandbox",
            "--disable-setuid-sandbox",
            "--disable-gpu",
            "--disable-gpu-sandbox",
            "--disable-crash-reporter",
            "--disable-breakpad",
            "--hide-scrollbars",
            "--no-first-run",
            "--disable-background-networking",
            "--disable-component-update",
            "--disable-extensions",
            f"--user-data-dir={profile}",
            f"--window-size={width},{height}",
            "--force-device-scale-factor=1",
            f"--screenshot={output}",
            html_path.as_uri(),
        ]
        result = subprocess.run(command, capture_output=True, text=True, timeout=60)
        if result.returncode != 0 or not output.exists():
            print(result.stderr[-2000:])
            raise SystemExit(f"Failed to render {name}")
        print(f"Rendered {name} ({width}x{height})")

    print(f"\n{len(FIXTURES)} synthetic screenshots written to {OUT}")


if __name__ == "__main__":
    main()
