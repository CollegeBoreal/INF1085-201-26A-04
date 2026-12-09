INF1085 — Atelier 5.Storage
Migration d'un disque virtuel vers un stockage NVMe sous Proxmox VE
Informations	Détails
Étudiant	Nassim Idir
Numéro étudiant	300151504
Cours	INF1085 — Administration Linux
Établissement	Collège Boréal
Date de réalisation	18 novembre 2026
Mise à jour	2 décembre 2026


1. Présentation du laboratoire
Ce laboratoire consiste à utiliser un stockage SSD NVMe sur un serveur Proxmox VE et à déplacer le disque d'une machine virtuelle vers ce stockage.

L'objectif est d'améliorer les performances potentielles du stockage et de comprendre le fonctionnement de la technologie LVM-Thin sous Linux.
Objectifs
- Vérifier les disques physiques du serveur.
- Analyser le stockage NVMe et son architecture LVM-Thin.
- Sauvegarder la machine virtuelle Debian.
- Migrer le disque virtuel vers le stockage NVMe.
- Supprimer l'ancien disque sur le stockage local.
- Vérifier le fonctionnement de la machine virtuelle.

2. Environnement de travail
Élément	Configuration
Hyperviseur	Proxmox VE 9.2.2
Nœud Proxmox	server238
Machine virtuelle	100 — Nassimidir
Système d'exploitation	Debian 13
Mémoire RAM initiale	2048 Mo
Disque virtuel	scsi0
Capacité du disque	32 Gio
Stockage initial	local-lvm
Stockage final	nvme-storage
Disque NVMe	/dev/nvme0n1
Capacité du NVMe	953,9 Gio
Groupe de volumes	nvme-vg
Thin Pool	data

Architecture du stockage
#chatgpt-mermaid-_r_218_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-_r_218_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_218_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_218_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-_r_218_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-_r_218_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-_r_218_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-_r_218_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-_r_218_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-_r_218_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-_r_218_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_218_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_218_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-_r_218_ p{margin:0;}#chatgpt-mermaid-_r_218_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-_r_218_ .label text,#chatgpt-mermaid-_r_218_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ .node rect,#chatgpt-mermaid-_r_218_ .node circle,#chatgpt-mermaid-_r_218_ .node ellipse,#chatgpt-mermaid-_r_218_ .node polygon,#chatgpt-mermaid-_r_218_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-_r_218_ .rough-node .label text,#chatgpt-mermaid-_r_218_ .node .label text,#chatgpt-mermaid-_r_218_ .image-shape .label,#chatgpt-mermaid-_r_218_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-_r_218_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-_r_218_ .rough-node .label,#chatgpt-mermaid-_r_218_ .node .label,#chatgpt-mermaid-_r_218_ .image-shape .label,#chatgpt-mermaid-_r_218_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-_r_218_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-_r_218_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_218_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-_r_218_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-_r_218_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-_r_218_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-_r_218_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-_r_218_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-_r_218_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-_r_218_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-_r_218_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-_r_218_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_218_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-_r_218_ .icon-shape,#chatgpt-mermaid-_r_218_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-_r_218_ .icon-shape p,#chatgpt-mermaid-_r_218_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-_r_218_ .icon-shape .label rect,#chatgpt-mermaid-_r_218_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-_r_218_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-_r_218_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-_r_218_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-_r_218_ [data-look="neo"].node rect,#chatgpt-mermaid-_r_218_ [data-look="neo"].cluster rect,#chatgpt-mermaid-_r_218_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-_r_218_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_218_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-_r_218_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-_r_218_-gradient);stroke-width:1px;}#chatgpt-mermaid-_r_218_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_218_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-_r_218_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-_r_218_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_218_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-_r_218_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-_r_218_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_218_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-_r_218_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_218_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(0, 79, 153);}#chatgpt-mermaid-_r_218_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(0, 79, 153);}#chatgpt-mermaid-_r_218_ .node tspan[font-weight="normal"],#chatgpt-mermaid-_r_218_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-_r_218_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-width:1px;}#chatgpt-mermaid-_r_218_ .node rect,#chatgpt-mermaid-_r_218_ .node circle,#chatgpt-mermaid-_r_218_ .node ellipse,#chatgpt-mermaid-_r_218_ .node polygon,#chatgpt-mermaid-_r_218_ .node path{fill:rgb(229, 243, 255);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-_r_218_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-_r_218_ .mermaid-decision .label-container{fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-dasharray:2,2;}#chatgpt-mermaid-_r_218_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-_r_218_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_218_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}Proxmox VE - server238Disque système SDADisque SSD NVMeVG pvelocal-lvmnvme0n1p1nvme-vgThin Pool datanvme-storageVM 100 - Nassimidir






3. Vérification des stockages disponibles
J'ai accédé au Shell du serveur Proxmox afin de vérifier les différents stockages disponibles.
pvesm status


Cette commande permet d'afficher les stockages configurés, leur capacité, leur utilisation et leur état.
Stockage	Type	État
local	Directory	Actif
local-lvm	LVM-Thin	Actif
nvme-storage	LVM-Thin	Actif

Le stockage NVMe était déjà configuré sur notre serveur partagé. Son taux d'utilisation était d'environ 0,82 % lors de cette vérification.
Figure 1 — Vérification des stockages Proxmox




4. Identification de la machine virtuelle
J'ai affiché la liste des machines virtuelles hébergées sur le serveur.
qm list


Cette commande permet de vérifier les identifiants, les noms, les états et les ressources des machines virtuelles.

Ma machine virtuelle correspond à la VM 100.
Paramètre	Valeur
VMID	100
Nom	Nassimidir
État	running
Mémoire RAM	2048 Mo
Disque virtuel	32 Gio

Figure 2 — Identification de la VM 100




5. Vérification de la configuration initiale
Avant de déplacer le disque, j'ai vérifié la configuration de ma machine virtuelle.
qm config 100


Le résultat indique que le disque principal scsi0 se trouve initialement sur le stockage local-lvm.
scsi0: local-lvm:vm-100-disk-0,iothread=1,size=32G


Figure 3 — Configuration initiale du disque virtuel




6. Préparation de la migration
6.1. Vérification des snapshots
Avant de déplacer le disque, j'ai vérifié la présence de snapshots associés à ma machine virtuelle.
qm listsnapshot 100


Résultat :
current    You are here!


Aucun snapshot nommé n'était présent avant la migration.
Figure 4 — Vérification des snapshots de la VM 100



6.2. Arrêt de la machine virtuelle
Pour effectuer la migration dans de bonnes conditions, j'ai procédé à un arrêt contrôlé de ma machine virtuelle.
qm shutdown 100


J'ai ensuite vérifié son état.
qm status 100


Résultat :
status: stopped


Figure 5 — Arrêt de la machine virtuelle avant migration




7. Sauvegarde de la machine virtuelle
Avant de déplacer le disque vers le stockage NVMe, j'ai réalisé une sauvegarde afin de protéger les données de ma machine virtuelle.
7.1. Vérification des sauvegardes existantes
pvesm list local --content backup


Aucune sauvegarde n'était présente dans la liste du stockage local au moment de cette vérification.
Figure 6 — Vérification des sauvegardes existantes



7.2. Vérification de l'espace disponible
df -h /var/lib/vz


Ressource	Capacité
Espace total	77 Gio
Espace utilisé	9,5 Gio
Espace disponible	63 Gio
Taux d'utilisation	14 %

L'espace disponible permettait d'envisager une sauvegarde de ma machine virtuelle.
Figure 7 — Vérification de l'espace disponible sur le serveur



7.3. Création de la sauvegarde
J'ai utilisé la commande vzdump pour créer une sauvegarde compressée de ma VM 100.
vzdump 100 --storage local --mode stop --compress zstd


Paramètre	Fonction
100	Identifiant de la machine virtuelle
--storage local	Destination de la sauvegarde
--mode stop	Sauvegarde en mode arrêt
--compress zstd	Compression de la sauvegarde

La sauvegarde s'est terminée avec succès.
Backup job finished successfully


L'archive compressée occupait environ 3,64 Gio.
Figure 8 — Création de la sauvegarde de la VM 100



7.4. Vérification du fichier de sauvegarde
pvesm list local --content backup


Le fichier suivant apparaît dans le stockage local :
vzdump-qemu-100-2026_11_18-12_12_25.vma.zst


Figure 9 — Confirmation de la présence de la sauvegarde




8. Migration du disque vers le stockage NVMe
Après avoir sauvegardé et arrêté ma machine virtuelle, j'ai lancé le déplacement de son disque principal vers le stockage nvme-storage.
qm move_disk 100 scsi0 nvme-storage


J'ai ensuite vérifié la configuration.
qm config 100


Le transfert du disque de 32 Gio s'est terminé à 100 %.
Configuration après migration
scsi0: nvme-storage:vm-100-disk-0,iothread=1,size=32G
unused0: local-lvm:vm-100-disk-0


Le disque principal est désormais hébergé sur le stockage NVMe. L'ancien disque est temporairement conservé sous le nom unused0.
Figure 10 — Migration du disque vers nvme-storage terminée à 100 %



Schéma de migration
#chatgpt-mermaid-_r_24r_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-_r_24r_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_24r_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-_r_24r_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-_r_24r_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-_r_24r_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-_r_24r_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-_r_24r_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-_r_24r_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-_r_24r_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-_r_24r_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_24r_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_24r_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-_r_24r_ p{margin:0;}#chatgpt-mermaid-_r_24r_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-_r_24r_ .label text,#chatgpt-mermaid-_r_24r_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ .node rect,#chatgpt-mermaid-_r_24r_ .node circle,#chatgpt-mermaid-_r_24r_ .node ellipse,#chatgpt-mermaid-_r_24r_ .node polygon,#chatgpt-mermaid-_r_24r_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-_r_24r_ .rough-node .label text,#chatgpt-mermaid-_r_24r_ .node .label text,#chatgpt-mermaid-_r_24r_ .image-shape .label,#chatgpt-mermaid-_r_24r_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-_r_24r_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-_r_24r_ .rough-node .label,#chatgpt-mermaid-_r_24r_ .node .label,#chatgpt-mermaid-_r_24r_ .image-shape .label,#chatgpt-mermaid-_r_24r_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-_r_24r_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-_r_24r_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_24r_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-_r_24r_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-_r_24r_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-_r_24r_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-_r_24r_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-_r_24r_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-_r_24r_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-_r_24r_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-_r_24r_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-_r_24r_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-_r_24r_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-_r_24r_ .icon-shape,#chatgpt-mermaid-_r_24r_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-_r_24r_ .icon-shape p,#chatgpt-mermaid-_r_24r_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-_r_24r_ .icon-shape .label rect,#chatgpt-mermaid-_r_24r_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-_r_24r_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-_r_24r_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-_r_24r_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-_r_24r_ [data-look="neo"].node rect,#chatgpt-mermaid-_r_24r_ [data-look="neo"].cluster rect,#chatgpt-mermaid-_r_24r_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-_r_24r_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_24r_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-_r_24r_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-_r_24r_-gradient);stroke-width:1px;}#chatgpt-mermaid-_r_24r_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_24r_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-_r_24r_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-_r_24r_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_24r_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-_r_24r_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-_r_24r_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_24r_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-_r_24r_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-_r_24r_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(0, 79, 153);}#chatgpt-mermaid-_r_24r_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(0, 79, 153);}#chatgpt-mermaid-_r_24r_ .node tspan[font-weight="normal"],#chatgpt-mermaid-_r_24r_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-_r_24r_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-width:1px;}#chatgpt-mermaid-_r_24r_ .node rect,#chatgpt-mermaid-_r_24r_ .node circle,#chatgpt-mermaid-_r_24r_ .node ellipse,#chatgpt-mermaid-_r_24r_ .node polygon,#chatgpt-mermaid-_r_24r_ .node path{fill:rgb(229, 243, 255);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-_r_24r_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-_r_24r_ .mermaid-decision .label-container{fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-dasharray:2,2;}#chatgpt-mermaid-_r_24r_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-_r_24r_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-_r_24r_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}local-lvmDisque virtuel 32 Gionvme-storageVM 100Migration






9. Vérification après la migration
9.1. Redémarrage de la machine virtuelle
Après le déplacement du disque, j'ai redémarré ma machine virtuelle.
qm start 100


Vérification de son état :
qm status 100


Résultat :
status: running


Figure 11 — Redémarrage de la VM 100 après migration



9.2. Vérification du disque depuis Debian
Depuis le terminal de ma machine virtuelle Debian, j'ai exécuté la commande suivante :
lsblk


Le système reconnaît correctement le disque virtuel sda de 32 Gio ainsi que ses partitions.

Cette vérification confirme que Debian reconnaît toujours son disque après la migration.
Figure 12 — Vérification du disque virtuel depuis Debian



9.3. Vérification du stockage NVMe
Depuis le Shell Proxmox :
pvesm list nvme-storage


Le résultat confirme la présence du volume suivant :
nvme-storage:vm-100-disk-0


Paramètre	Valeur
Machine virtuelle	100
Volume	vm-100-disk-0
Stockage	nvme-storage
Capacité	32 Gio
Taille en octets	34359738368

Figure 13 — Confirmation de la présence du disque sur le NVMe




10. Suppression de l'ancien disque et libération du stockage local
Après avoir vérifié le fonctionnement de Debian sur le nouveau stockage, j'ai procédé à la suppression de l'ancien disque virtuel présent sur local-lvm.
10.1. Vérification avant la suppression
Dans l'interface graphique Proxmox, j'ai accédé au menu :

VM 100 → Hardware

Les deux disques apparaissaient dans la configuration.
Disque	Stockage
Hard Disk (scsi0)	nvme-storage
Unused Disk 0	local-lvm

Figure 14 — Présence de l'ancien disque sur local-lvm



10.2. Suppression de l'ancien disque
J'ai sélectionné uniquement Unused Disk 0 dans l'interface Proxmox, puis utilisé l'option Remove pour supprimer l'ancien volume.

L'équivalent en ligne de commande est :
qm set 100 --delete unused0


Le disque principal scsi0, hébergé sur nvme-storage, a été conservé.
Figure 15 — Configuration après la suppression de l'ancien disque



10.3. Vérification de la configuration finale
J'ai exécuté les commandes suivantes :
qm config 100
lvs


La configuration finale indique :
scsi0: nvme-storage:vm-100-disk-0,iothread=1,size=32G


La ligne unused0 n'apparaît plus dans la configuration de ma machine virtuelle.

La commande lvs confirme également que le volume vm-100-disk-0 n'est plus présent dans le groupe de volumes pve.
Figure 16 — Confirmation de la libération du stockage local



Résultat de la migration
Vérification	Résultat
Disque principal sur NVMe	✅ Confirmé
Ancien disque inutilisé	✅ Supprimé
Volume source sur local-lvm	✅ Supprimé
Capacité du disque virtuel	✅ 32 Gio
Fonctionnement de Debian	✅ Confirmé

L'ancien volume a bien été supprimé. L'espace physique effectivement récupéré dépend de la quantité de données précédemment allouées dans le stockage LVM-Thin.

11. Analyse du stockage NVMe et de LVM-Thin
11.1. Identification des disques physiques
J'ai utilisé la commande suivante pour afficher les disques et les partitions du serveur Proxmox.
lsblk -o NAME,SIZE,FSTYPE,TYPE,MOUNTPOINTS


Disque	Capacité	Fonction
sda	273,4 Gio	Disque système
nvme0n1	953,9 Gio	Disque SSD NVMe
nvme0n1p1	Environ 953,9 Gio	Partition LVM

Figure 17 — Identification du disque NVMe et de ses partitions



11.2. Vérification des volumes physiques et des groupes de volumes
Pour vérifier les volumes physiques, j'ai utilisé :
pvs


Pour afficher les groupes de volumes :
vgs


Volume physique	Groupe de volumes	Capacité
/dev/sda3	pve	272,40 Gio
/dev/nvme0n1p1	nvme-vg	953,87 Gio

Figure 18 — Vérification des volumes physiques et groupes LVM



11.3. Vérification des volumes logiques et du Thin Pool
lvs -a -o lv_name,vg_name,lv_size,pool_lv,data_percent,metadata_percent


Cette commande permet de vérifier les volumes logiques, leur capacité et leur utilisation.
Propriété	Résultat
Groupe de volumes	nvme-vg
Thin Pool	data
Capacité du Thin Pool	953,63 Gio
Données utilisées	1,77 %
Métadonnées utilisées	10,90 %
Disque de la VM 100	vm-100-disk-0
Capacité du disque	32 Gio

Figure 19 — Vérification du Thin Pool et des volumes logiques NVMe



Architecture finale du stockage
Disque SSD NVMe : /dev/nvme0n1
│
├── Capacité : 953,9 Gio
│
└── Partition : /dev/nvme0n1p1
    │
    └── Physical Volume (PV)
        │
        └── Volume Group : nvme-vg
            │
            └── Thin Pool : data
                │
                ├── Capacité : 953,63 Gio
                │
                └── vm-100-disk-0
                    │
                    ├── Capacité : 32 Gio
                    └── VM 100 — Nassimidir


Fonctionnement de LVM
Composant	Description
PV	Volume physique utilisé par LVM
VG	Groupe de volumes physiques
LV	Volume logique
Thin Pool	Allocation dynamique de l'espace de stockage
nvme-storage	Stockage NVMe déclaré dans Proxmox

Le stockage NVMe étant déjà configuré sur le serveur partagé, aucune réinitialisation du disque physique n'a été nécessaire.

12. Bilan final du laboratoire
953,9 Gio
Capacité NVMe

32 Gio
Disque migré

100 %
Migration terminée


Opération	Résultat
Vérification des stockages Proxmox	✅ Réussie
Identification de la VM 100	✅ Réussie
Vérification des snapshots	✅ Réussie
Arrêt de la machine virtuelle	✅ Réussi
Sauvegarde de la VM	✅ Réussie
Migration vers nvme-storage	✅ Réussie
Redémarrage de Debian	✅ Réussi
Vérification du disque NVMe	✅ Réussie
Suppression de l'ancien disque	✅ Réussie
Libération du volume local-lvm	✅ Confirmée
Vérification des volumes LVM	✅ Réussie


13. Conclusion
Ce laboratoire m'a permis de mettre en pratique mes connaissances en administration Linux, en virtualisation et en gestion du stockage sous Proxmox VE.

J'ai réussi à sauvegarder ma machine virtuelle Debian, puis à déplacer son disque principal de 32 Gio du stockage local-lvm vers le stockage nvme-storage.

Après la migration, j'ai vérifié le fonctionnement de Debian, supprimé l'ancien disque inutilisé et confirmé la libération du volume source.

J'ai également approfondi mes connaissances sur les volumes physiques, les groupes de volumes, les volumes logiques et le fonctionnement de LVM-Thin.

Les objectifs de migration, de sauvegarde et de libération du stockage source ont été atteints.

14. Références
- Documentation officielle Proxmox VE
- Documentation Debian
- Documentation Linux LVM

Réalisé par Nassim Idir — 300151504

INF1085 — Administration Linux — Collège Boréal
