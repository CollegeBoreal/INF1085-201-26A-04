# Smart Wallet 3D — Portefeuille personnel et tableau de bord financier

**Auteur :** Medjras Aymen Mohamed Amine  
**Numéro étudiant :** B300150496  
**Environnement :** Proxmox VE 9.2.2 — server237, Ubuntu 26.10  
**Application :** [http://10.7.237.166:8080](http://10.7.237.166:8080)

## 1. Présentation

Smart Wallet 3D est une application web de démonstration permettant de gérer des dépenses et des budgets associés à trois cartes fictives (TD, Scotia et Amex). Le projet s'inspire du concept LEDGER // 3D présenté par Anouar Airn, avec une implémentation distincte.

Fonctionnalités : retournement des cartes en 3D, budget disponible calculé dans le navigateur à partir des dépenses du mois, modification des budgets, ajout et suppression des transactions, recherche et export CSV. Les données sont conservées dans PostgreSQL.

## 2. Architecture

| Composant | Configuration |
|---|---|
| Hyperviseur | Proxmox VE, server237 |
| Système | Ubuntu 26.10 |
| IP de la VM | 10.7.237.166 |
| Frontend | HTML, CSS, JavaScript — `/var/www/smart-wallet/index.html` |
| Serveur web | Nginx, port 8080 |
| Backend | Node.js / Express, 127.0.0.1:3000 |
| Base de données | PostgreSQL, smartwallet, tables expenses et budgets |
| Service | systemd, smart-wallet.service |

## 3. Vérification de la VM

Dans le shell Ubuntu :

```bash
lsb_release -a
hostname -I
sudo apt update
```

## 4. Transfert du script depuis Windows

Dans PowerShell, après avoir téléchargé `install-wallet.sh` :

```powershell
scp -O "$env:USERPROFILE\Downloads\install-wallet.sh" ubuntu@10.7.237.166:/home/ubuntu/
ssh ubuntu@10.7.237.166
```

L'option `-O` utilise le protocole SCP historique, car le transfert initial a échoué avec `subsystem request failed on channel 0`.

Dans Ubuntu :

```bash
ls -l ~/install-wallet.sh
chmod +x ~/install-wallet.sh
bash ~/install-wallet.sh
```

## 5. Correction et vérification finale

Le script initial a atteint la configuration de Nginx et l'activation du service, mais le test final a échoué car curl était absent. Les commandes de correction sont :

```bash
sudo apt install curl -y
sudo systemctl restart postgresql
sudo systemctl restart smart-wallet
sudo systemctl restart nginx
systemctl is-active smart-wallet nginx postgresql
curl -I http://localhost:8080
curl --fail http://localhost:8080/api/data
```

Les trois services doivent afficher `active` et l'API doit renvoyer des données JSON. La réussite de ces tests et l'affichage dans le navigateur restent à confirmer par des captures.

## 6. Code complet du script d'installation

Le script ci-dessous reprend le fichier utilisé lors du déploiement. La seule correction apportée ici est l'ajout de `curl` à la liste des dépendances pour une nouvelle installation. Ne pas relancer inutilement sur une instance déjà installée : le script régénère le mot de passe de la base et réécrit les fichiers de configuration.

```bash
#!/usr/bin/env bash
set -euo pipefail
sudo apt-get install -y nginx nodejs npm postgresql openssl curl
sudo systemctl enable --now postgresql
sudo install -d -m 755 /opt/smart-wallet /var/www/smart-wallet
cd /opt/smart-wallet
sudo npm install --prefix /opt/smart-wallet express pg
PASS=$(openssl rand -hex 24)
if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='smartwallet'" | grep -q 1; then sudo -u postgres psql -c "CREATE ROLE smartwallet LOGIN PASSWORD '$PASS'"; else sudo -u postgres psql -c "ALTER ROLE smartwallet PASSWORD '$PASS'"; fi
if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='smartwallet'" | grep -q 1; then sudo -u postgres createdb -O smartwallet smartwallet; fi
sudo -u postgres psql -d smartwallet <<'SQL'
CREATE TABLE IF NOT EXISTS expenses(id serial primary key, card text not null, merchant text not null, category text not null, amount numeric(12,2) check(amount>0), created_at timestamptz default now());
CREATE TABLE IF NOT EXISTS budgets(card text primary key, amount numeric(12,2) check(amount>=0));
INSERT INTO budgets VALUES ('TD',1500),('Scotia',2000),('Amex',3000) ON CONFLICT DO NOTHING;
GRANT SELECT,INSERT,DELETE ON expenses TO smartwallet;
GRANT USAGE,SELECT ON SEQUENCE expenses_id_seq TO smartwallet;
GRANT SELECT,UPDATE ON budgets TO smartwallet;
SQL
sudo tee /opt/smart-wallet/server.js >/dev/null <<'JS'
const express=require('express'),{Pool}=require('pg'); const app=express(),db=new Pool(); app.use(express.json());
app.get('/api/data',async(req,res)=>{try{res.json({expenses:(await db.query('SELECT * FROM expenses ORDER BY id DESC')).rows,budgets:(await db.query('SELECT * FROM budgets ORDER BY card')).rows})}catch(e){res.status(500).json({error:'Database error'})}});
app.post('/api/expenses',async(req,res)=>{try{let {card,merchant,category,amount}=req.body;if(!['TD','Scotia','Amex'].includes(card)||typeof merchant!=='string'||!merchant.trim()||typeof category!=='string'||!Number.isFinite(Number(amount))||Number(amount)<=0)return res.sendStatus(400);await db.query('INSERT INTO expenses(card,merchant,category,amount) VALUES($1,$2,$3,$4)',[card,merchant,category,amount]);res.sendStatus(201)}catch(e){res.sendStatus(400)}});
app.delete('/api/expenses/:id',async(req,res)=>{try{await db.query('DELETE FROM expenses WHERE id=$1',[req.params.id]);res.sendStatus(204)}catch(e){res.sendStatus(400)}});
app.put('/api/budgets/:card',async(req,res)=>{try{await db.query('UPDATE budgets SET amount=$1 WHERE card=$2',[req.body.amount,req.params.card]);res.sendStatus(204)}catch(e){res.sendStatus(400)}});app.listen(3000,'127.0.0.1');
JS
sudo install -m 600 /dev/null /etc/smart-wallet.env
printf 'PGHOST=127.0.0.1\nPGUSER=smartwallet\nPGDATABASE=smartwallet\nPGPASSWORD=%s\n' "$PASS" | sudo tee /etc/smart-wallet.env >/dev/null
sudo tee /etc/systemd/system/smart-wallet.service >/dev/null <<'UNIT'
[Unit]
Description=Smart Wallet API
After=network.target postgresql.service
[Service]
User=www-data
WorkingDirectory=/opt/smart-wallet
EnvironmentFile=/etc/smart-wallet.env
ExecStart=/usr/bin/node /opt/smart-wallet/server.js
Restart=on-failure
NoNewPrivileges=true
[Install]
WantedBy=multi-user.target
UNIT
sudo tee /var/www/smart-wallet/index.html >/dev/null <<'HTML'
<!doctype html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Smart Wallet 3D</title><style>*{box-sizing:border-box}body{background:#101827;color:#e8eefb;font:16px system-ui;margin:auto;max-width:1050px;padding:28px}h1{font-size:38px}section{background:#1b2639;border-radius:18px;padding:20px;margin:20px 0}.cards{display:flex;gap:18px;flex-wrap:wrap;perspective:1000px}.card{width:280px;height:165px;position:relative;transform-style:preserve-3d;transition:transform .6s;cursor:pointer}.card.flip{transform:rotateY(180deg)}.face{position:absolute;inset:0;border-radius:18px;padding:22px;background:linear-gradient(135deg,#315c8d,#17233d);backface-visibility:hidden;box-shadow:0 10px 20px #0005}.back{transform:rotateY(180deg)}input,select,button{padding:10px;border-radius:8px;border:1px solid #53627a;background:#26354b;color:white;margin:4px}button{cursor:pointer;background:#315c8d}table{width:100%;border-collapse:collapse}td,th{text-align:left;padding:10px;border-bottom:1px solid #40506a}small{color:#a5b8d4}progress{width:100%;accent-color:#55cba0}</style><h1>Smart Wallet / 3D</h1><small>Medjras Aymen Mohamed Amine · Démonstration financière</small><section><h2>Portefeuille</h2><div class="cards" id="cards"></div></section><section><h2>Budget mensuel</h2><div id="budgets"></div></section><section><h2>Transactions</h2><form id="form"><select name="card"><option>TD</option><option>Scotia</option><option>Amex</option></select><input name="merchant" placeholder="Commerçant" required><select name="category"><option>Épicerie</option><option>Transport</option><option>Restaurant</option><option>Abonnements</option><option>Autres</option></select><input name="amount" type="number" min="0.01" step="0.01" placeholder="Montant CAD" required><button>Ajouter</button></form><input id="search" placeholder="Rechercher"><button id="export">Exporter CSV</button><table><thead><tr><th>Carte</th><th>Commerçant</th><th>Catégorie</th><th>Montant</th><th></th></tr></thead><tbody id="rows"></tbody></table></section><p id="status">Connexion...</p><script>
let data={expenses:[],budgets:[]};const $=id=>document.getElementById(id),money=n=>Number(n).toFixed(2)+' $';function el(tag,t){let e=document.createElement(tag);e.textContent=t;return e}async function api(path,method='GET',body){let r=await fetch('/api/'+path,{method,headers:{'Content-Type':'application/json'},body:body?JSON.stringify(body):undefined});if(!r.ok)throw Error('Erreur API');return r}async function load(){try{data=await(await api('data')).json();$('status').textContent='● DB: PostgreSQL connected';render()}catch(e){$('status').textContent=e.message}}function render(){ $('cards').replaceChildren();$('budgets').replaceChildren();for(let b of data.budgets){let spent=data.expenses.filter(x=>x.card===b.card&&new Date(x.created_at).getMonth()===new Date().getMonth()&&new Date(x.created_at).getFullYear()===new Date().getFullYear()).reduce((s,x)=>s+Number(x.amount),0);let c=el('div','');c.className='card';c.tabIndex=0;c.onclick=()=>c.classList.toggle('flip');c.onkeydown=e=>{if(e.key==='Enter')c.click()};let f=el('div','');f.className='face';f.append(el('h2',b.card),el('p','•••• •••• •••• 1234'),el('small','CARTE FICTIVE'));let back=el('div','');back.className='face back';back.append(el('h3','Budget disponible'),el('p',money(Number(b.amount)-spent)));c.append(f,back);$('cards').append(c);let line=el('div','');line.append(el('p',b.card+' : '+money(spent)+' / '+money(b.amount)));let p=el('progress','');p.max=Math.max(1,Number(b.amount));p.value=spent;let i=el('input','');i.type='number';i.min=0;i.value=b.amount;let btn=el('button','Modifier');btn.onclick=async()=>{try{await api('budgets/'+b.card,'PUT',{amount:i.value});load()}catch(e){alert(e.message)}};line.append(p,i,btn);$('budgets').append(line)}renderRows()}function renderRows(){$('rows').replaceChildren();for(let x of data.expenses.filter(x=>[x.card,x.merchant,x.category].join(' ').toLowerCase().includes($('search').value.toLowerCase()))){let tr=el('tr','');for(let v of [x.card,x.merchant,x.category,money(x.amount)])tr.append(el('td',v));let td=el('td',''),b=el('button','Supprimer');b.onclick=async()=>{try{await api('expenses/'+x.id,'DELETE');load()}catch(e){alert(e.message)}};td.append(b);tr.append(td);$('rows').append(tr)}}$('search').oninput=renderRows;$('form').onsubmit=async e=>{e.preventDefault();try{await api('expenses','POST',Object.fromEntries(new FormData(e.target)));e.target.reset();load()}catch(e){alert(e.message)}};$('export').onclick=()=>{let csv=v=>'"'+String(v).replace(/^[=+@-]/,"'$&").replaceAll('"','""')+'"';let a=el('a','');a.href=URL.createObjectURL(new Blob(['Carte,Commerçant,Catégorie,Montant\n'+data.expenses.map(x=>[x.card,x.merchant,x.category,x.amount].map(csv).join(',')).join('\n')],{type:'text/csv'}));a.download='transactions.csv';a.click();URL.revokeObjectURL(a.href)};load();</script></html>
HTML
sudo tee /etc/nginx/sites-available/smart-wallet >/dev/null <<'NGINX'
server {
 listen 8080;
 server_name _;
 root /var/www/smart-wallet;
 index index.html;
 location / { try_files $uri $uri/ =404; }
 location /api/ { proxy_pass http://127.0.0.1:3000; }
}
NGINX
sudo ln -sfn /etc/nginx/sites-available/smart-wallet /etc/nginx/sites-enabled/smart-wallet
sudo nginx -t
sudo systemctl daemon-reload
sudo systemctl enable smart-wallet nginx
sudo systemctl restart smart-wallet nginx
sleep 2
curl --fail http://127.0.0.1:8080/api/data
printf '\nOpen http://%s:8080\n' "$(hostname -I | awk '{print $1}')"

```

## 7. Accès et sécurité

Ouvrir **[Smart Wallet 3D](http://10.7.237.166:8080)** depuis un ordinateur pouvant joindre le réseau privé de la VM. Cette adresse n'est pas un lien public Internet.

L'API écoute uniquement sur localhost, le service fonctionne sous www-data et le mot de passe PostgreSQL est généré automatiquement et enregistré dans un fichier protégé. Ne jamais publier `/etc/smart-wallet.env` ni utiliser de vraies données bancaires. L'application ne dispose pas d'authentification utilisateur ni de HTTPS : elle doit rester dans un environnement de démonstration privé.

## 8. Captures et conclusion

Captures à ajouter au dépôt GitHub : vérification Ubuntu et IP, installation, état des services, interface web et test d'ajout d'une transaction. Le déploiement a atteint l'activation du service ; la validation finale doit être effectuée sur la VM.
