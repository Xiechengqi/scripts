#!/usr/bin/env bash

#
# 2026/12/18
# xiechengqi
# Upgrade Freehand Cli
#

source /etc/profile
BASEURL="https://install.xiecq.top"
source <(curl -SsL $BASEURL/tool/common.sh)

BASEPATH=`dirname $(readlink -f ${BASH_SOURCE[0]})` && cd $BASEPATH

main() {
# check location
countryCode=$(check_if_in_china)
[ ".${countryCode}" = "." ] && ERROR "Get country location fail ..."
INFO "Location: ${countryCode}"

# environment
serviceName="freehand"
binary="freehand"

[ "$(uname -s)" = "Linux" ] || ERROR "Only Linux is supported ..."
case "$(uname -m)" in
  x86_64|amd64) arch="x64" ;;
  aarch64|arm64) arch="arm64" ;;
  *) ERROR "Unsupported architecture: $(uname -m)" ;;
esac

versionUrl="https://api.github.com/repos/Xiechengqi/FreeHand/releases/latest"
[ "${countryCode}" = "China" ] && versionUrl="${GITHUB_PROXY}/${versionUrl}"
version=$(curl -SsL "${versionUrl}" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
if [ -z "${version}" ] || [ "${version}" = "null" ]; then
  ERROR "Could Not Get Latest Version ..."
fi
versionNumber="${version#v}"
INFO "Latest Version: ${version}"
INFO "Current Version: $(${binary} --version)"
EXEC "sleep 5"

installPath="/data/${serviceName}"
downloadUrl="https://github.com/Xiechengqi/FreeHand/releases/download/${version}/freehand-${versionNumber}-linux-${arch}.tar.gz"
[ "${countryCode}" = "China" ] && downloadUrl="${GITHUB_PROXY}/${downloadUrl}"

# check
ps -ef | grep -v grep | grep -v upgrade.sh | grep ${binary} && ERROR "${serviceName} Is Running, Can Not Upgrade ..."

# download tarball into staging dir; data symlink and env stay untouched
tmpPath="${installPath}/bin.new"
EXEC "rm -rf ${tmpPath}"
EXEC "mkdir -p ${tmpPath}"
EXEC "curl -SsL ${downloadUrl} | tar zx --no-same-owner -C ${tmpPath}/ && chmod +x ${tmpPath}/${binary}"
EXEC "${tmpPath}/${binary} --version"

# backup and replace
EXEC "rm -rf ${installPath}/bin.bak"
[ -d "${installPath}/bin" ] && EXEC "mv ${installPath}/bin ${installPath}/bin.bak"
EXEC "mv ${tmpPath} ${installPath}/bin"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# cleanup backup
EXEC "rm -rf ${installPath}/bin.bak"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"

}

main $@
