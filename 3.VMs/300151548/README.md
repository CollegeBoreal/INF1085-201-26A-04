# Travail 3 — Machine virtuelle Ubuntu Server

**Étudiant** — Yanis Saaoui (300151548)  
**Groupe** — 2

## Objectif

Créer une machine virtuelle Ubuntu Server dans Proxmox, lui attribuer
les ressources nécessaires et vérifier son démarrage ainsi que sa
connexion réseau.

## Démarche du labo

1. Créer une VM sur le serveur Proxmox du groupe et choisir un VMID libre.
2. Sélectionner l’image ISO d’Ubuntu Server.
3. Configurer le processeur, la mémoire, le disque virtuel et
   l’interface réseau dans Proxmox.
4. Démarrer la VM, installer Ubuntu Server, puis retirer l’ISO pour
   redémarrer sur le disque virtuel.

## Capture du labo en groupe

Cette capture illustre la configuration matérielle d’une VM du groupe
dans Proxmox.

![Configuration matérielle de la VM dans Proxmox](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/3.VMs/300153602/images/vm-materiel.jpg?raw=true)

## Vérifications dans Ubuntu

```bash
hostnamectl
ip -br addr
lsblk
```

`hostnamectl` affiche le nom de la machine, `ip -br addr` affiche les
interfaces et leurs adresses, et `lsblk` affiche les disques et les
partitions détectés.

La capture documente la configuration matérielle. Le démarrage d’Ubuntu,
le VMID et l’adresse IP de ma VM restent à confirmer.
