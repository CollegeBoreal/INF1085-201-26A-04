#!/usr/bin/env bash
set -e

printf 'Nom de la machine\n'
hostname

printf '\nAdresses IPv4\n'
ip -br -4 addr

printf '\nEspace disque de la partition racine\n'
df -h /
