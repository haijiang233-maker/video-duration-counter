# 视频时长统计

这是一个用于统计文件夹内视频总时长的小工具，适合剪辑、短剧素材整理、成片交付核对等场景。

## 它能做什么

- 递归扫描一个文件夹里的常见视频文件。
- 统计视频数量、总时长、总秒数。
- 显示每个视频的时长。
- 列出无法读取时长的视频，方便排查。
- Windows 版本会自动把统计结果复制到剪贴板。

## 下载

- Mac 版本：下载 `VideoDurationCounter-mac-v1.zip`，解压后得到 `VideoDurationCounter.app`。
- Windows 版本：下载 `VideoDurationCounter-windows.zip`，解压后得到两个文件：
  - `VideoDurationCounter.bat`
  - `VideoDurationCounter.ps1`

## Mac 使用方法

1. 下载 `VideoDurationCounter-mac-v1.zip`。
2. 解压后打开 `VideoDurationCounter.app`。
3. 按窗口提示选择要统计的视频文件夹。
4. 等待统计完成，查看总时长和总秒数。

如果 macOS 提示“无法打开”，可以右键点击 `VideoDurationCounter.app`，选择“打开”，再确认一次。

## Windows 使用方法

1. 下载 `VideoDurationCounter-windows.zip` 并解压。
2. 确保 `VideoDurationCounter.bat` 和 `VideoDurationCounter.ps1` 放在同一个文件夹里。
3. 把要统计的视频文件夹拖到 `VideoDurationCounter.bat` 上。
4. 等待黑色窗口输出统计结果。
5. 统计结果会自动复制到剪贴板，可以直接粘贴到微信、文档或表格里。

如果不拖文件夹，直接双击 `VideoDurationCounter.bat`，它会统计工具所在文件夹里的视频。

## 支持的视频格式

`mp4`、`mov`、`m4v`、`avi`、`mkv`、`webm`、`wmv`、`flv`、`mpeg`、`mpg`、`3gp`、`mts`、`m2ts`、`ts`

## 注意

- 工具只在本机读取视频时长，不会上传视频文件。
- 如果个别视频显示“无法读取时长”，通常是系统无法识别该文件的媒体信息。
- Windows 上如果安装了 `ffprobe`，工具会优先使用它读取时长；没有安装也可以正常尝试使用系统信息读取。
