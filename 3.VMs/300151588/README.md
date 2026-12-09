<img width="1672" height="941" alt="6e265f54-5af6-461f-8624-85edf606513b" src="https://github.com/user-attachments/assets/7dacf09c-7d6d-4708-8e25-e2f5e314f326" />

Rapport — Création d’un compte administrateur dans Proxmox VE

Objectif : Sécuriser l’accès à Proxmox VE en utilisant un compte administrateur individuel plutôt que le compte partagé root@pam.

J’ai créé une nouvelle machine virtuelle nommée AnissCh, avec 2 Go de mémoire vive, 2 cœurs CPU et un disque virtuel de 32 Go. J’ai également créé un compte Linux associé à mon identifiant Boréal B300152247, puis configuré un compte Proxmox correspondant et lui ai attribué le rôle Administrator.

J’ai vérifié la création de l’utilisateur avec la commande id B300152247 et consulté les utilisateurs et les permissions avec les commandes pveum user list et pveum acl list. Enfin, j’ai réussi à me connecter à l’interface Web de Proxmox avec mon compte personnel.

Résultat : La machine virtuelle a été créée et le compte personnel a été configuré. Cette approche permet d’identifier individuellement les administrateurs et d’améliorer la traçabilité des actions effectuées sur le serveur.
<img width="1672" height="941" alt="f7d11254-e36b-424c-a2cd-b2203f23850b" src="https://github.com/user-attachments/assets/26af9467-f9e3-4a41-9787-92ca921bbf72" />
<img width="1774" height="887" alt="673632500-cc087ead-5fed-4c41-adb7-620fc220a8ca" src="https://github.com/user-attachments/assets/c78e85f4-4f10-403e-830c-69d9e8e1761c" />



