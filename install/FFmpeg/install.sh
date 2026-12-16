#!/usr/bin/env bash

#
# 2026/12/16
# xiechengqi
# Install ffmpeg ffplay ffprobe
#

source /etc/profile
BASEURL="https://install.xiecq.top"
source <(curl -SsL $BASEURL/tool/common.sh)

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
[ ".${version}" != "." ] && [ ".${version}" != ".null" ] && version="latest"
INFO "version: ${version}"

installPath="/data/${serviceName}"
downloadUrl="https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz"
[ "${countryCode}" = "China" ] && downloadUrl="${GITHUB_PROXY}/${downloadUrl}"

# check
! which ${binary} && ! which ffplay && ! which ffprobe || ERROR "${binary} has been installed, please remove $(which ${binary}) first ..."

# check install path
EXEC "rm -rf ${installPath}"
EXEC "mkdir -p ${installPath}/src"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar -xJf -C ${installPath}/src/ && mv -v ${installPath}/src/bin/* ${installPath}/bin/"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "rm -f -v /usr/local/bin/ffplay && ln -fs ${installPath}/bin/ffplay /usr/local/bin/ffplay"
EXEC "rm -f -v /usr/local/bin/ffprobe && ln -fs ${installPath}/bin/ffprobe /usr/local/bin/ffprobe"
EXEC "${binary} -version" && ${binary} -version

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/FFmpeg/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"

}

main $@
