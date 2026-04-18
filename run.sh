#!/bin/bash
set -e

###############################################################################
# preliminaries

mkdir -p /root/.config/vdirsyncer
mkdir -p /root/.local/share/

###############################################################################
# config expansion

echo ---
echo "expanding templates"
envsubst < /root/vdirsyncer.conf.template > /root/.config/vdirsyncer/config

echo ---
echo "vdirsyncer config"
cat /root/.config/vdirsyncer/config
echo ---

###############################################################################
# web dav intial synchronization

yes | vdirsyncer discover contacts
yes | vdirsyncer discover birthdays
vdirsyncer sync

###############################################################################
# verification

if [[ -z "$LOCAL_CONTACTS_PATH" || ! -d "$LOCAL_CONTACTS_PATH" ]]; then
  echo "LOCAL_CONTACTS_PATH= "$LOCAL_CONTACTS_PATH" is invalid" && exit 1
  exit 1
fi
if [[ -z "$LOCAL_CALENDAR_PATH" || ! -d "$LOCAL_CALENDAR_PATH" ]]; then
  echo "LOCAL_CALENDAR_PATH= "$LOCAL_CALENDAR_PATH" is invalid" && exit 2
  exit 1
fi


INTERNAL_CONTACTS_PATH=$(find "$LOCAL_CONTACTS_PATH" -mindepth 1 -maxdepth 1 -type d -print -quit)
INTERNAL_CALENDAR_PATH=$(find "$LOCAL_CALENDAR_PATH" -mindepth 1 -maxdepth 1 -type d -print -quit)

echo ---
echo local contacts path = $LOCAL_CONTACTS_PATH
echo internal contacts = $INTERNAL_CONTACTS_PATH
echo ---
echo local calendar path = $LOCAL_CONTACTS_PATH
echo internal calendar = $INTERNAL_CALENDAR_PATH
echo ---

if [[ -z "$INTERNAL_CONTACTS_PATH" || ! -d "$INTERNAL_CONTACTS_PATH" ]]; then
  echo "INTERNAL_CONTACTS_PATH= "$INTERNAL_CONTACTS_DIR" is invalid" && exit 1
  exit 2
fi
if [[ -z "$INTERNAL_CALENDAR_PATH" || ! -d "$INTERNAL_CALENDAR_PATH" ]]; then
  echo "INTERNAL_CALENDAR_PATH= "$INTERNAL_CALENDAR_PATH" is invalid" && exit 2
  exit 2
fi

###############################################################################
# clear all extant calendar events

echo ---
echo clearing old calendar events
echo ---
rm "$INTERNAL_CALENDAR_PATH"/*
vdirsyncer sync --force-delete birthdays
echo ---
echo done
echo ---

###############################################################################
# calendar generation

echo ---
echo converting contacts...
for file in "$LOCAL_CONTACTS_PATH"/**/*.vcf; do
  stem=$(basename $file .vcf)
  python3 /root/vcf_to_ics.py -i "$file" -o "$INTERNAL_CALENDAR_PATH"/"$stem".ics -n "$CALENDAR_NAME"
done
echo ---
echo done
echo ---
ls $INTERNAL_CALENDAR_PATH

###############################################################################
# final sync

vdirsyncer sync 

