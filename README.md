# 小七键盘 · 王文哲开发

独立 iOS 输入法：小七真人帧动画坐键盘上方，长腿左右踩键。打字舒服第一，照微信输入法尺寸。

- 显示名：小七键盘
- 宿主包名：`com.wangwenzhe.xiaoqikeyboard`
- 扩展包名：`com.wangwenzhe.xiaoqikeyboard.keyboard`
- 工程：`XiaoQiKeyboard.xcodeproj`，scheme `XiaoQiApp`
- 素材（帧图+音效）base64 内嵌 Swift 分片 `XiaoQiKeyboard/Assets*.swift`，运行时解码，不依赖资源文件
- 功能：拼音26/9键、英文、符号、emoji、整句候选、长按连删/放大、滑动空格移光标、按键音三套+踩键声、震动

## 打包
GitHub Actions workflow 在 `.github/workflows/build-ipa.yml`：push 到 main 自动 macos 未签名打包，产物 `dist/XiaoQiKeyboard-unsigned.ipa` 提交回仓库并上传 artifact。老公自己证书签名整包安装，设置里启用键盘。

若 workflow 文件不在仓库里（推送权限限制），需在 GitHub 网页手动新建 `.github/workflows/build-ipa.yml`，内容照仓库里 `workflow-build-ipa.yml.txt` 粘贴一次，之后全自动。
