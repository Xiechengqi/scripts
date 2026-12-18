#!/usr/bin/env bash

#
# 2026/11/30
# xiechengqi
# Install Pi Cli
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
serviceName="pi"
binary="pi"

versionUrl="https://api.github.com/repos/earendil-works/pi/releases/latest"
[ "${countryCode}" = "China" ] && versionUrl="${GITHUB_PROXY}/${versionUrl}"
version=$(curl -SsL ${versionUrl} | jq -r .tag_name)
[ ".${version}" != "." ] && [ ".${version}" != ".null" ] && version="v1.7.0"
INFO "version: ${version}"

installPath="/data/${serviceName}"
downloadUrl="https://github.com/earendil-works/pi/releases/download/${version}/pi-linux-x64.tar.gz"
[ "${countryCode}" = "China" ] && downloadUrl="${GITHUB_PROXY}/${downloadUrl}"

# check
which ${binary} &> /dev/null && YELLOW "${binary} has been installed, please remove $(which ${binary}) first ..." && return 0

# check install path
EXEC "rm -rf ${installPath}"
EXEC "mkdir -p ${installPath}/bin"

# link data dir
export PI_HOME="$HOME/.pi"
EXEC "mkdir -p ${PI_HOME}"
EXEC "ln -fs ${PI_HOME} ${installPath}/data"

# env
cat >> ${installPath}/env << EOF
export PI_HOME=\$HOME/.pi/agent
export PI_BASE_URL=xxx
export PI_API_KEY=xxx
# Anthropic API(without /v1 anthropic-messages) OR OpenAI API(with /v1 openai-completions)
export PI_API_TYPE=openai-completions
export PI_MODEL=
mkdir -p \${PI_HOME} && echo -e "{\"providers\":{\"custom-api\":{\"baseUrl\":\"\${PI_BASE_URL}\",\"api\":\"\${PI_API_TYPE}\",\"apiKey\":\"PI_API_KEY\",\"models\":[{\"id\":\"\${PI_MODEL}\"}]}}}" > \${PI_HOME}/models.json
alias pi="PI_CODING_AGENT_DIR=\${PI_HOME} PI_API_KEY=\${PI_API_KEY} pi --provider custom-api --model \${PI_MODEL} --api-key \${PI_API_KEY}"
EOF
EXEC "chmod 600 ${installPath}/env"
INFO "sed -i \"\#${installPath}/env#d\" $HOME/.profile" && sed -i "\#${installPath}/env#d" $HOME/.profile && EXEC "echo 'source ${installPath}/env' >> $HOME/.profile"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar zx --strip-components 1 -C ${installPath}/bin/"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/Pi/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
YELLOW "env: ${insatllPath}/env"
cat ${installPath}/env

}

main $@
