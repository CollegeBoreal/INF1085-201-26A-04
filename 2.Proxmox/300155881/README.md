 # Rapport de mise en place et d’installation de Proxmox VE

Nom : sadoun fairouz  
Numéro étudiant : 300155881  
Cours :INF1085 — Groupe 4

 1. Présentation

L’objectif de ce laboratoire était d’installer Proxmox VE 9 sur un serveur HP ProLiant DL360 G7, de comprendre les difficultés de démarrage liées à un matériel ancien et de vérifier le fonctionnement du serveur après l’installation.

 2. Préparation et démarrage du serveur

J’ai travaillé avec mon groupe sur un serveur HP ProLiant équipé de 64 Go de mémoire RAM et de deux processeurs Intel Xeon E5540 à 2,53 GHz. Au démarrage, le BIOS affichait huit cœurs physiques et indiquait que l’Hyperthreading était activé.

![Démarrage du serveur](images/01-demarrage.jpeg)

Nous avons utilisé le menu de démarrage F11 et l’option USB DriveKey pour démarrer à partir du support d’installation de Proxmox VE 9.2.

![Menu de démarrage](images/02-boot-usb.jpeg)

 3. Modification des paramètres de démarrage

Dans le menu de Proxmox, nous avons accédé aux paramètres GNU GRUB avec la touche `e` et ajouté `nomodeset` à la ligne `linux`. Ce paramètre permet d’éviter certains problèmes graphiques liés au matériel ancien. Le démarrage peut ensuite être lancé avec Ctrl+X ou F10.

![Menu Proxmox](images/03-menu-proxmox.jpeg)

![Paramètres GRUB](images/04-grub.jpeg)

4. Installation de Proxmox VE

Nous avons suivi les étapes de l’installateur graphique, accepté la licence, sélectionné le disque et configuré les paramètres régionaux ainsi que le compte administrateur root.

![Licence](images/05-licence.jpeg)

Lors de la première tentative, le disque sélectionné était `/dev/nvme0n1`, un SSD SK Hynix de 1 To (953,87 Gio affichés). Le système de fichiers indiqué dans le résumé était ext4.

![Sélection du disque](images/06-disque.jpeg)

Nous avons sélectionné le Canada et le clavier U.S. English. Le fuseau horaire indiqué dans le résumé de la première tentative était America/Cambridge_Bay.

![Configuration régionale](images/07-localisation.jpeg)

Nous avons renseigné les informations du compte administrateur, sans publier le mot de passe dans ce rapport.

![Configuration administrative](images/08-administration.jpeg)

 5. Configuration réseau

Nous avons configuré les paramètres réseau suivants :

| Paramètre | Valeur |
|---|---|
| Interface | nic0 |
| Nom du serveur | server239 |
| FQDN | server239.labinfo.local |
| Adresse IP | 10.7.236.239/23 |
| Masque | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |

![Configuration réseau](images/17-reseau.jpeg)

 6. Difficultés rencontrées et dépannage

Nous avons lancé l’installation, mais la première tentative a échoué lors de l’installation du paquet `liblockfile-bin_1.17-2_amd64.deb`.

![Lancement de l’installation](images/09-installation.jpeg)

![Erreur rencontrée](images/10-erreur.jpeg)

Après cet échec, nous avons redémarré le serveur et accédé au menu de gestion iLO 3. Nous avons également travaillé sur le contrôleur de stockage HP Smart Array P410i.

![Menu iLO](images/11-ilo.jpeg)

Nous avons reconfiguré un volume RAID 5 à partir de trois disques SAS de 146,8 Go chacun. Le contrôleur affichait une capacité logique de 273,4 Go. La configuration a été enregistrée avec succès.

![Configuration RAID 5](images/12-raid5.jpeg)

![Configuration enregistrée](images/13-raid-enregistre.jpeg)

Nous avons ensuite relancé l’installation de Proxmox. La cause exacte de l’échec initial n’a pas été confirmée.

 7. Résultat de l’installation et vérification réseau

La nouvelle tentative a réussi. L’installateur a affiché « Installation successful! ». Après le redémarrage, nous avons pu ouvrir une session locale avec le compte root.

![Installation réussie](images/14-installation-reussie.jpeg)

![Connexion root](images/15-connexion-root.jpeg)

J’ai vérifié la communication avec la passerelle à l’aide de la commande :

```bash
ping 10.7.237.1
```

Les cinq réponses visibles confirment que la passerelle était joignable.

![Test ping](images/16-test-ping.jpeg)

L’adresse de gestion affichée par le serveur était `https://10.7.236.239:8006/`. L’accès effectif depuis un navigateur reste à vérifier.

 8. Vérifications demandées par le professeur

Les commandes suivantes permettent de compléter la vérification finale. Les résultats de ces commandes restent à relever sur le serveur.

| Commande | Utilité |
|---|---|
| `cat /proc/cmdline` | Vérifier les paramètres actifs du noyau |
| `lscpu` | Vérifier les processeurs, cœurs et threads |
| `nproc` | Afficher le nombre de processeurs logiques disponibles |
| `lsmem` | Vérifier la mémoire |
| `lsblk` | Afficher les disques et volumes |
| `lspci` | Afficher les périphériques PCI |
| `lsmod` | Afficher les modules du noyau |
| `ip a` | Vérifier les interfaces et adresses IP |

Le résultat attendu pour `nproc` est 16 selon les consignes du laboratoire. Je dois encore vérifier ce résultat ainsi que la présence permanente de `nomodeset` après redémarrage.

 9. Questions de réflexion

1. À quoi sert le paramètre nomodeset ?

Il empêche l’utilisation du Kernel Mode Setting pendant le démarrage et permet d’utiliser un mode vidéo minimal pour éviter certains problèmes graphiques.

 2. Pourquoi un ancien BIOS peut-il nécessiter acpi=off ?

Un ancien BIOS peut fournir des informations ACPI incompatibles avec un noyau Linux moderne. Désactiver ACPI peut aider au dépannage du démarrage, mais peut aussi limiter certaines fonctions de gestion matérielle et énergétique. Mes captures ne confirment pas son utilisation.

 3. Quelle est la différence entre ACPI et APIC ?

ACPI permet au système de gérer les informations matérielles et l’énergie. APIC permet de gérer et de distribuer les interruptions entre les processeurs.

 4. Pourquoi nolapic peut-il réduire le nombre de processeurs visibles ?

Ce paramètre désactive le contrôleur local d’interruptions. Cela peut empêcher le fonctionnement normal du SMP et limiter Linux à un seul processeur logique.

5. Quelle commande permet de vérifier les paramètres réellement utilisés lors du démarrage ?

```bash
cat /proc/cmdline
```

 10. Conclusion

Ce laboratoire m’a permis de comprendre comment installer Proxmox VE sur un serveur physique, modifier les paramètres de démarrage, configurer le réseau et travailler sur le stockage RAID. Malgré l’échec de la première tentative, nous avons réussi à installer Proxmox, à démarrer le serveur et à communiquer avec la passerelle. Il reste à documenter les vérifications finales des processeurs et du matériel sous Linux.
