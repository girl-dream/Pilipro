# 编译Windows

```ps1
# 要在项目根目录下才能正确设置当前环境变量
$env:GITHUB_WORKSPACE = (Get-Location).Path
$env:FLUTTER_ROOT = (Get-Command flutter).Source -replace '\\bin\\flutter\.bat$',''
# 拉取依赖
flutter pub get
# 应用平台补丁
./lib/scripts/patch.ps1 windows
./lib/scripts/media_kit_windows_d3d11.ps1
# 编译
flutter build windows --release --no-pub
```
