ARG GO_IMAGE=rancher/hardened-build-base:v1.26.11b2

FROM ${GO_IMAGE} AS base

RUN set -x && \
    apk --no-cache add \
    git \
    make

FROM base AS builder
ARG TARGETARCH
ARG PKG=github.com/kubernetes/autoscaler
RUN git clone https://${PKG}.git $GOPATH/src/${PKG}
ARG TAG
WORKDIR $GOPATH/src/${PKG}/addon-resizer
RUN git branch -a
RUN git checkout addon-resizer-${TAG} -b ${TAG}
RUN ls

COPY go-mod-overrides ./go-mod-overrides
RUN go-mod-replacer -local ./go-mod-overrides

RUN GIT_COMMIT=$(git rev-parse --short HEAD) \
    GOARCH=${TARGETARCH} \
    GO_LDFLAGS="-linkmode=external \
    -X ${PKG}/pkg/version.GitCommit=${GIT_COMMIT} \
    -X ${PKG}/pkg/version.Version=${TAG} \
    " go-build-static.sh -gcflags=-trimpath=${GOPATH}/src -o pod_nanny ./nanny/main/

RUN go-assert-static.sh pod_nanny
RUN if [ "${TARGETARCH}" = "amd64" ]; then \
        go-assert-boring.sh pod_nanny; \
    fi
RUN install -s pod_nanny /usr/local/bin

FROM scratch
COPY --from=builder /usr/local/bin/pod_nanny /pod_nanny
ENTRYPOINT ["/pod_nanny"]
