# 发版

在[个人 Gitea](https://gitea.anylocate.cc/anylocate/subtitle-workbench/actions) 选择 `main`，设置 `release_tag` 为本次版本标签。推送受保护的版本标签也会启动发版。使用同一提交构建。日常推送不发版。

## macOS

在本机安装带 libass 的 FFmpeg，运行 npm ci、npm run test:media 和 npm run desktop:package -- --publish never。Intel 和 Apple Silicon 的 DMG 请使用不同文件名。打包、签名和公证均由维护者在自己的 Mac 上完成。

## 下载和发布

从同一条成功的 Gitea 流水线下载 `windows`、`android` 的作业归档。只取各归档中 `release-files/` 目录内的文件，核对版本、提交和架构。加入本机生成的 macOS 成品。将成品原样上传到同一标签的 GitHub Release 草稿，检查校验值后再发布。GitHub Actions 不构建发布包。

## 容器镜像

- ghcr.io/uniseem/subtitle-workbench（linux/amd64）。可用 IMAGE_OVERRIDE_WEB 指定有权限的目标。

## 构建条件

- 默认生成 OCI 归档。需要推送时，在个人 Gitea 设置 Actions Secrets 中的 GHCR_USER 和 GHCR_TOKEN，将令牌设为掩码，发版流水线传 push_images=1。
- Android 保留原来的 debug APK。Windows 需要 Node.js 和带 libass 的 FFmpeg。

使用 Release 工作流。核对归档内的 commit、tag 和 sha256 后解开 bundle.tar.gz，发版产物保留 14 天。仅在明确授权时填写推送开关或手动发布作业名。
