# Kali container for the Mac (`just kali`): Kali's command-line tools in
# Colima, with the engagement vault mounted at /root/engagements.
# Rebuild for updates: just kali-build (then: docker rm -f kali)
FROM kalilinux/kali-rolling
ARG TOOLS=kali-linux-headless
ENV DEBIAN_FRONTEND=noninteractive
# openvpn/wireguard: run HTB/client VPNs here, not on the Mac
RUN apt-get update \
 && apt-get install -y "$TOOLS" zsh rlwrap asciinema openvpn wireguard-tools iproute2 \
 && apt-get clean && rm -rf /var/lib/apt/lists/*
WORKDIR /root/engagements
CMD ["sleep", "infinity"]
