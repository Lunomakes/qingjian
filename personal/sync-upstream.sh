#!/bin/sh
# main 保持与上游 qingjian-team/qingjian 一致，个人改动在 personal 分支上 rebase 到最新上游，
# 再打包成 pkg 装到 /Library/Input Methods（覆盖官方版的位置，postinstall 自动注册，不用注销）
set -e
cd "$(dirname "$0")/.."
export PATH="$HOME/.cargo/bin:$PATH"
git fetch --multiple upstream origin
# 别处推过 personal 时本机这份落后，rebase 后强推会被拒，先停下手动合
if ! git merge-base --is-ancestor origin/personal personal; then
  echo "本地 personal 不包含 origin/personal 的提交，先手动合并后再同步" >&2
  exit 1
fi
git push origin upstream/main:main
git rebase upstream/main personal
git push --force-with-lease origin personal
apps/macos/scripts/bundle.sh --pkg
pkg="$(ls -t target/pkg/qingjian-*-macos-*.pkg | head -1)"
sudo -n installer -pkg "$pkg" -target /
# postinstall 注册过，但装完后系统偶尔仍把青简从输入源里摘掉，以当前用户身份再注册一次
"/Library/Input Methods/Qingjian.app/Contents/MacOS/qingjian-macos" --register
# 菜单栏的输入法菜单缓存着重装前的启用状态，青简会一直显示成灰色；重启菜单代理（launchd 自动拉起）重读
killall TextInputMenuAgent 2>/dev/null || true
