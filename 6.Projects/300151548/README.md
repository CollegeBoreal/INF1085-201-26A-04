# 6.Projects — État de ma VM Kali

Yanis Saaoui · 300151548 · Groupe 2

Ce script Bash affiche le nom de la machine, ses adresses IPv4 et l’espace disponible sur la partition racine. Il est prévu pour la VM Kali 108.

## Exécution

Depuis le dossier du projet, lancer la commande suivante dans Kali.

```bash
bash etat-vm.sh
```

## Résultat

Le script a été testé sur la VM 108 dans Proxmox. Il a affiché le nom `kali-yanis`, l’adresse IPv4 `10.7.236.192/23` sur `eth0` et 14 Go disponibles sur la partition racine.

![Exécution du script dans Kali](capture-test.jpg)
