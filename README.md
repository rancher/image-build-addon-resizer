# image-build-addon-resizer
This repo build the hardened, statically linked `addon-resizer` binary from [kubernetes/autoscaler](https://github.com/kubernetes/autoscaler/addon-resizer) (published upstream as `registry.k8s.io/addon-resizer`) and packages it in a scratch image.

The resulting image is published to [rancher/hardened-addon-resizer](https://hub.docker.com/r/rancher/hardened-addon-resizer).

Binaries are compiled against [rancher/hardened-build-base](https://github.com/rancher/image-build-base), using the Go native FIPS 140-3 cryptographic module snapshot `v1.26.0`.