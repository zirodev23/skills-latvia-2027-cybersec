# Contestant workstation: you work from here (Task 1 HTTP/nmap, Task 2 ssh/scp, Task 3 curl)
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
# Competition allows `man`, but the Docker image ships without man pages and with a stub `man`:
# reinstall the base packages with their pages, then put the real `man` back (last step below).
RUN rm -f /etc/dpkg/dpkg.cfg.d/excludes && apt-get update \
    && apt-get install -y --reinstall --no-install-recommends $(dpkg-query -W -f '${Package} ') \
    && apt-get install -y --no-install-recommends \
      openssh-client curl nmap nano less vim-tiny iproute2 iputils-ping dnsutils netcat-openbsd \
      man-db manpages sudo ca-certificates python3 jq \
    && rm -f /usr/bin/man && dpkg-divert --quiet --remove --rename /usr/bin/man \
    && apt-get clean && rm -rf /var/lib/apt/lists/* && (mandb -q || true) \
    && useradd -m -s /bin/bash candidate && echo 'candidate ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/candidate
USER candidate
WORKDIR /home/candidate
CMD ["sleep", "infinity"]
