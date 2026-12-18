#!/usr/bin/env bash

#
# 2026/12/03
# xiechengqi
# Install Oh My Pi Cli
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
serviceName="omp"
binary="omp"

versionUrl="https://build.stencil.so/api/products"
version=$(curl -SsL ${versionUrl} | jq -r .products[1].latest.version)
[ ".${version}" != "." ] && [ ".${version}" != ".null" ] && version="19.4.1"
INFO "version: ${version}"

installPath="/data/${serviceName}"
id=$(curl -SsL ${versionUrl} | jq -r .products[1].latest.id)
downloadUrl="https://dl.stencil.so/builds/omp/${id}/omp-linux-x64"

# check
which ${binary} &> /dev/null && YELLOW "${binary} has been installed, please remove $(which ${binary}) first ..." && return 0

# check install path
EXEC "rm -rf ${installPath}"
EXEC "mkdir -p ${installPath}/bin"

# link data dir
export OMP_HOME="$HOME/.omp"
EXEC "mkdir -p ${OMP_HOME}"
EXEC "ln -fs ${OMP_HOME} ${installPath}/data"

# env
cat >> ${installPath}/env << EOF
# Anthropic API(without /v1 anthropic-messages) OR OpenAI API(with /v1 openai-completions)
export OMP_HOME=\$HOME/.omp/agent
export OMP_API_TYPE=openai-completions
export OMP_BASE_URL=
export OMP_API_KEY=
export OMP_MODEL=
mkdir -p \${OMP_HOME} && echo -e "{\"providers\":{\"custom-api\":{\"baseUrl\":\"\${OMP_BASE_URL}\",\"api\":\"\${OMP_API_TYPE}\",\"apiKey\":\"OMP_API_KEY\",\"models\":[{\"id\":\"\${OMP_MODEL}\"}]}}}" > \${OMP_HOME}/models.json
alias omp="OMP_CODING_AGENT_DIR=\${OMP_HOME} OMP_API_KEY=\${OMP_API_KEY} omp --provider custom-api --model \${OMP_MODEL} --api-key \${OMP_API_KEY}"
EOF
EXEC "chmod 600 ${installPath}/env"
INFO "sed -i \"\#${installPath}/env#d\" $HOME/.profile" && sed -i "\#${installPath}/env#d" $HOME/.profile && EXEC "echo 'source ${installPath}/env' >> $HOME/.profile"

# download tarball
EXEC "curl -SsL ${downloadUrl} -o ${installPath}/bin/${binary} && chmod +x ${installPath}/bin/${binary}"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/OMP/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
YELLOW "env: ${insatllPath}/env"
cat ${installPath}/env

}

main $@
