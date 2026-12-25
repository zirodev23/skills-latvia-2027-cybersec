# "Company system" from the presentation: Ubuntu + systemd + Apache + SSH + UFW.
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
# Competition allows `man`, but the Docker image ships without man pages and with a stub `man`:
# reinstall the base packages with their pages, then put the real `man` back (last step below).
RUN rm -f /etc/dpkg/dpkg.cfg.d/excludes && apt-get update \
    && apt-get install -y --reinstall --no-install-recommends $(dpkg-query -W -f '${Package} ') \
    && apt-get install -y --no-install-recommends \
      systemd systemd-sysv dbus apache2 apache2-utils openssh-server ufw sudo nano less vim-tiny \
      iproute2 iputils-ping curl ca-certificates openssl man-db manpages acl python3 util-linux \
      rsyslog procps net-tools nmap \
    && rm -f /usr/bin/man && dpkg-divert --quiet --remove --rename /usr/bin/man \
    && apt-get clean && rm -rf /var/lib/apt/lists/* \
    && (mandb -q || true)
COPY files/ /opt/lab-build/
RUN bash /opt/lab-build/build.sh && rm -rf /opt/lab-build
STOPSIGNAL SIGRTMIN+3
CMD ["/sbin/init"]
