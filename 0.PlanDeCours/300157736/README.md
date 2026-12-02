# Administration Linux — INF1085

**Souhila Azzouz · 300157736 · Collège Boréal, Toronto**  
Automne 2026 · Techniques des systèmes informatiques

## Mon parcours dans le cours

Je souhaite apprendre à installer un serveur Linux, à gérer les comptes et les permissions, puis à surveiller les services pour comprendre d’où vient un problème. Ces compétences me serviront en soutien informatique et en administration de systèmes.

## Installation et virtualisation

Proxmox VE permet d’héberger plusieurs machines virtuelles sur un serveur physique. Chaque machine virtuelle peut exécuter son propre système Linux.

![Un serveur physique héberge Proxmox VE, qui exécute deux machines virtuelles Linux.](images/virtualisation.svg)

[Mon rapport du laboratoire Proxmox](../../2.Proxmox/300157736/README.md)

## Administration et dépannage

Pour diagnostiquer un problème de service, je peux vérifier son état avec `systemctl status`, puis consulter ses messages avec `journalctl -u`.

![Exemple SSH sur Ubuntu Server : vérifier le service ssh puis consulter son journal.](images/diagnostic.svg)
