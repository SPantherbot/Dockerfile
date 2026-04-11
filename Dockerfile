FROM ubuntu:latest

RUN apt update -y && apt upgrade -y && apt install -y locales curl ssh wget unzip
RUN localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8
ENV LANG en_US.UTF-8

ARG NGROK_TOKEN
ENV NGROK_TOKEN=${NGROK_TOKEN}

# Install ngrok via official method (much cleaner)
RUN curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null && \
    echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | tee /etc/apt/sources.list.d/ngrok.list && \
    apt update && apt install ngrok -y

RUN mkdir -p /run/sshd /root/.ngrok

# Configure SSH
RUN echo 'PermitRootLogin yes' >> /etc/ssh/sshd_config && \
    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config && \
    echo "root:odiyaan" | chpasswd

# Create the startup script correctly
RUN echo '#!/bin/bash' > /odiyaan.sh && \
    echo 'set -e' >> /odiyaan.sh && \
    echo '' >> /odiyaan.sh && \
    echo '# Configure ngrok authtoken' >> /odiyaan.sh && \
    echo "ngrok config add-authtoken ${NGROK_TOKEN}" >> /odiyaan.sh && \
    echo '' >> /odiyaan.sh && \
    echo '# Start ngrok tunnel on port 22 (no --region flag needed)' >> /odiyaan.sh && \
    echo 'ngrok tcp 22 &' >> /odiyaan.sh && \
    echo '' >> /odiyaan.sh && \
    echo '# Wait a moment for ngrok to establish tunnel' >> /odiyaan.sh && \
    echo 'sleep 3' >> /odiyaan.sh && \
    echo '' >> /odiyaan.sh && \
    echo '# Fetch and display the ngrok URL for debugging' >> /odiyaan.sh && \
    echo 'curl -s http://localhost:4040/api/tunnels | python3 -c "import sys, json; data=json.load(sys.stdin); print(f\"\\n✅ SSH Tunnel URL: {data[\'tunnels\'][0][\'public_url\']}\\\\n\")" 2>/dev/null || true' >> /odiyaan.sh && \
    echo '' >> /odiyaan.sh && \
    echo '# Start SSH daemon' >> /odiyaan.sh && \
    echo '/usr/sbin/sshd -D' >> /odiyaan.sh

RUN chmod +x /odiyaan.sh

EXPOSE 80 8080 443 22

CMD ["/odiyaan.sh"]
