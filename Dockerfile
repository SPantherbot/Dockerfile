FROM ubuntu:latest

RUN apt update -y && apt upgrade -y && apt install -y locales ssh wget unzip curl
RUN localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8
ENV LANG en_US.UTF-8

ARG NGROK_TOKEN
ENV NGROK_TOKEN=${NGROK_TOKEN}

# Download latest ngrok (updated URL)
RUN curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null && \
    echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | tee /etc/apt/sources.list.d/ngrok.list && \
    apt update && apt install ngrok -y

RUN mkdir /run/sshd

# Create the startup script
RUN echo '#!/bin/bash' > /odiyaan.sh && \
    echo "ngrok config add-authtoken ${NGROK_TOKEN}" >> /odiyaan.sh && \
    echo "ngrok tcp --region in 22 &" >> /odiyaan.sh && \
    echo '/usr/sbin/sshd -D' >> /odiyaan.sh

RUN echo 'PermitRootLogin yes' >> /etc/ssh/sshd_config && \
    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config && \
    echo "root:odiyaan" | chpasswd

RUN chmod +x /odiyaan.sh

EXPOSE 80 8080 443 22

CMD ["/odiyaan.sh"]
