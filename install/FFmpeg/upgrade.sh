#!/usr/bin/env bash

#
# 2026/12/16
# xiechengqi
# Upgrade ffmpeg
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
serviceName="ffmpeg"
binary="ffmpeg"

versionUrl="https://api.github.com/repos/FFmpeg-Builds/FFmpeg-Builds/releases/latest"
[ "${countryCode}" = "China" ] && versionUrl="${GITHUB_PROXY}/${versionUrl}"
version=$(curl -SsL ${versionUrl} | jq -r .tag_name)
INFO "Latest Version: ${version}"
INFO "Current Version: $(${binary} -version | head -1)"
EXEC "sleep 5"

installPath="/data/${serviceName}"
downloadUrl="https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz"
[ "${countryCode}" = "China" ] && downloadUrl="${GITHUB_PROXY}/${downloadUrl}"

# check
ps -ef | grep -v grep | grep -v upgrade.sh | grep ${binary} && ERROR "${serviceName} Is Running, Can Not Upgrade ..."

# backup
INFO "mv -v ${installPath}/bin/${binary} ${installPath}/bin/${binary}.bak" && mv -v ${installPath}/bin/${binary} ${installPath}/bin/${binary}.bak
INFO "mv -v ${installPath}/bin/ffplay ${installPath}/bin/ffplay.bak" && mv -v ${installPath}/bin/ffplay ${installPath}/bin/ffplay.bak
INFO "mv -v ${installPath}/bin/ffprobe ${installPath}/bin/ffprobe.bak" && mv -v ${installPath}/bin/ffprobe ${installPath}/bin/ffprobe.bak

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar -xJf -C ${installPath}/src/ && mv -v ${installPath}/src/bin/* ${installPath}/bin/"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "rm -f -v /usr/local/bin/ffplay && ln -fs ${installPath}/bin/ffplay /usr/local/bin/ffplay"
EXEC "rm -f -v /usr/local/bin/ffprobe && ln -fs ${installPath}/bin/ffprobe /usr/local/bin/ffprobe"
EXEC "${binary} -version" && ${binary} -version

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
}

main $@
