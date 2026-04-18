FROM debian:13-slim

###############################################################################
# Resolve dependencies

RUN apt-get update && apt-get install -y \
    vdirsyncer \
    gettext \
    python3 \
    python3-pip \
    python3-venv \
    wget

###############################################################################
# Install icssplit tool

RUN python3 -m venv /root/.venv
RUN . /root/.venv/bin/activate && pip install icssplit

###############################################################################
# Get VCF-to-ICS, note potential caching issue

RUN wget -P /root "https://raw.githubusercontent.com/matthewKeville/VCF-to-ICS/refs/heads/master/vcf_to_ics.py"

###############################################################################
# ENV (set in .env)

ENV WEBDAV_CALENDAR_URL=
ENV WEBDAV_CONTACTS_URL=

ENV WEBDAV_USER=
ENV WEBDAV_PASSWORD=

ENV CALENDAR_NAME=

###############################################################################
# ENV (do not set)

ENV XDG_CONFIG_HOME=/root/.config
ENV XDG_DATA_HOME=/root/.local/share
ENV LOCAL_CALENDAR_PATH=/root/.config/vdirsyncer/data/calendar/birthdays
ENV LOCAL_CONTACTS_PATH=/root/.config/vdirsyncer/data/addressbook/contacts

###############################################################################
# Files
COPY vdirsyncer.conf.template /root/vdirsyncer.conf.template
COPY run.sh /usr/local/bin/run.sh
RUN chmod +x /usr/local/bin/run.sh

###############################################################################
# Entry
CMD ["/usr/local/bin/run.sh"]
