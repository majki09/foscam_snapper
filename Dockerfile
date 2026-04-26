FROM ubuntu:24.04

# install all dependencies
RUN apt update && apt install -y curl cron rclone tzdata

COPY [ "./docker-entrypoint.sh", "/" ]
COPY [ "./rclone.conf", "/root/.config/rclone/" ]
COPY --chmod=755  "./scripts" /root/scripts/
ENTRYPOINT [ "/docker-entrypoint.sh" ]

# copy crontabs for root user
ADD snap.job /etc/snapjob
RUN chmod 0777 /etc/snapjob
RUN crontab /etc/snapjob
