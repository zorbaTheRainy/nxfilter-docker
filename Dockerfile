ARG BASE_IMAGE=ubuntu:latest
ARG VER_NUM=4.7.5.8
ARG VENDOR_BASES="https://dn1.nxfilter.org https://pub.nxfilter.org https://nxfilter.org/pub"
ARG TZ
ARG BUILD_TIME

FROM ${BASE_IMAGE}

ARG VER_NUM
ARG VENDOR_BASES
ARG TZ
ARG BUILD_TIME

LABEL maintainer="Rob Asher, forked by ZorbaTheRainy to provide tags"
LABEL source="https://github.com/zorbaTheRainy/nxfilter-docker"
LABEL org.opencontainers.image.source="https://github.com/zorbaTheRainy/nxfilter-docker"
LABEL version="${VER_NUM}"
LABEL release-date="${BUILD_TIME}"

ENV TZ=${TZ:-Etc/UTC}

RUN apt -y update && apt -y upgrade \
  && apt -y install --no-install-recommends \
       dnsutils \
       iputils-ping \
       tzdata \
       curl \
  && apt -y install --no-install-recommends openjdk-21-jre-headless \
  && for base in ${VENDOR_BASES}; do \
       echo "Trying ${base}/nxfilter-${VER_NUM}.deb"; \
       curl -fL -O "${base}/nxfilter-${VER_NUM}.deb" && break; \
     done \
  && test -s "nxfilter-${VER_NUM}.deb" \
  && apt -y install --no-install-recommends "./nxfilter-${VER_NUM}.deb" \
  && apt -y clean autoclean \
  && apt -y autoremove \
  && rm -rf "./nxfilter-${VER_NUM}.deb" \
  && rm -rf /var/lib/apt /var/lib/dpkg /var/lib/cache /var/lib/log \
  && mkdir -p /nxfilter \
  && echo "${VER_NUM}" > /nxfilter/version.txt

EXPOSE 53/udp 19004/udp 80 443 19002 19003 19004

CMD ["/nxfilter/bin/startup.sh"]
