ARG GO_IMAGE=rancher/hardened-build-base:v1.26.12b2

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
    GOFIPS140=v1.26.0 \
    GO_LDFLAGS="-s \
    -X ${PKG}/pkg/version.GitCommit=${GIT_COMMIT} \
    -X ${PKG}/pkg/version.Version=${TAG} \
    " go-build-static.sh -gcflags=-trimpath=${GOPATH}/src -o /usr/local/bin/pod_nanny ./nanny/main/

RUN go-assert-static.sh /usr/local/bin/pod_nanny
RUN go-assert-fips.sh /usr/local/bin/pod_nanny

FROM scratch
COPY --from=builder /usr/local/bin/pod_nanny /pod_nanny
ENTRYPOINT ["/pod_nanny"]
