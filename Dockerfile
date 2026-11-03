# The starter chart, tested and published as a Helm chart repository.
#   docker build -t learn-helm .               # runs every test, then builds the repo
#   docker build --target test -t learn-helm:test .
#   docker run --rm -p 8080:8080 learn-helm
#   helm repo add learn-helm http://localhost:8080 && helm search repo learn-helm
# The runtime image is unprivileged nginx serving index.yaml and the .tgz files.

# ---- tools: pinned, checksum-verified helm, helm-unittest and kubeconform -----
FROM alpine:3.22 AS tools
ARG TARGETARCH=amd64
ARG HELM_VERSION=v4.3.1
ARG HELM_UNITTEST_VERSION=1.2.1
ARG KUBECONFORM_VERSION=v0.8.0
RUN apk add --no-cache bash coreutils curl git grep gawk sed tar \
 && adduser -D learner
WORKDIR /dl
RUN curl -fsSLO "https://get.helm.sh/helm-${HELM_VERSION}-linux-${TARGETARCH}.tar.gz" \
 && echo "$(curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-${TARGETARCH}.tar.gz.sha256sum" | awk '{print $1}')  helm-${HELM_VERSION}-linux-${TARGETARCH}.tar.gz" | sha256sum -c - \
 && tar -xzf "helm-${HELM_VERSION}-linux-${TARGETARCH}.tar.gz" --strip-components=1 "linux-${TARGETARCH}/helm" \
 && install -m 0755 helm /usr/local/bin/helm
RUN curl -fsSLO "https://github.com/yannh/kubeconform/releases/download/${KUBECONFORM_VERSION}/kubeconform-linux-${TARGETARCH}.tar.gz" \
 && curl -fsSL "https://github.com/yannh/kubeconform/releases/download/${KUBECONFORM_VERSION}/CHECKSUMS" \
    | grep " kubeconform-linux-${TARGETARCH}.tar.gz\$" | sha256sum -c - \
 && tar -xzf "kubeconform-linux-${TARGETARCH}.tar.gz" kubeconform \
 && install -m 0755 kubeconform /usr/local/bin/kubeconform \
 && rm -rf /dl/*
USER learner
# Helm 4 verifies plugin signatures by default; a git source has none to check.
RUN helm plugin install https://github.com/helm-unittest/helm-unittest.git \
      --version "v${HELM_UNITTEST_VERSION}" --verify=false

# ---- test: lint, unit tests, schema validation and every example script ------
FROM tools AS test
WORKDIR /home/learner/src
COPY --chown=learner:learner charts ./charts
COPY --chown=learner:learner examples ./examples
RUN bash examples/run-all.sh
RUN mkdir -p /home/learner/repo \
 && SOURCE_DATE_EPOCH=1767225600 helm package charts/hello-web -d /home/learner/repo \
 && helm repo index /home/learner/repo

# ---- runtime: a static Helm chart repository on port 8080 --------------------
FROM nginxinc/nginx-unprivileged:1.29-alpine AS runtime
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=test /home/learner/repo /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
