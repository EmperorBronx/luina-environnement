# Exécution sur un serveur distant (SSH, Linux)

Les agents `developer-database`, `developer-nodejs-back` et `developer-nodejs-front` peuvent travailler sur un serveur distant en SSH : lire des journaux, diagnostiquer un service, déployer une application, lancer des migrations. La skill [`developer-remote-ssh`](../.claude/skills/developer-remote-ssh/SKILL.md) (`/remote-ssh`) fixe leurs règles ; ce guide explique comment préparer le serveur et votre poste.

Le serveur distant est supposé tourner sous **Linux** (Debian/Ubuntu en exemple, RHEL/Rocky en variante).

## Principes

- **Connexion par alias et par clé uniquement.** Les agents n'utilisent jamais de mot de passe et ne connaissent ni l'adresse du serveur ni votre clé privée : ils appellent un alias défini dans votre `~/.ssh/config`.
- **Un alias par environnement** : `monprojet-dev`, `monprojet-staging`, `monprojet-prod`.
- **Lecture seule par défaut en production.** Toute écriture sur `prod`, et toute action destructrice sur n'importe quel environnement, demande votre confirmation explicite pour la commande précise.
- **Rien de secret dans le dépôt ni dans la conversation** : ni clé, ni mot de passe, ni contenu de `.env`.

## 1. Préparer le serveur Linux

Sur le serveur, avec un compte administrateur :

```bash
# Un utilisateur dédié aux interventions (sans mot de passe SSH)
sudo adduser --disabled-password --gecos "" deploy
sudo install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
# Ajoutez votre clé PUBLIQUE (jamais la privée)
echo "ssh-ed25519 AAAA... vous@poste" | sudo tee -a /home/deploy/.ssh/authorized_keys
sudo chown deploy:deploy /home/deploy/.ssh/authorized_keys && sudo chmod 600 /home/deploy/.ssh/authorized_keys
```

Durcissez `sshd` (`/etc/ssh/sshd_config.d/10-hardening.conf`), puis `sudo sshd -t && sudo systemctl reload ssh` :

```text
PasswordAuthentication no
PermitRootLogin no
PubkeyAuthentication yes
AllowUsers deploy
```

> Gardez une seconde session ouverte pendant que vous testez, pour ne pas vous enfermer dehors.

Droits `sudo` : donnez à `deploy` uniquement ce qui est nécessaire, sans mot de passe, par exemple `/etc/sudoers.d/deploy` (vérifié avec `visudo -c`) :

```text
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart api, /usr/bin/systemctl reload nginx, /usr/bin/journalctl
```

Pare-feu : ouvrez seulement SSH et les ports publics de l'application ; **jamais** le port du SGBD.

```bash
sudo ufw allow OpenSSH && sudo ufw allow 80,443/tcp && sudo ufw enable   # Debian/Ubuntu
```

## 2. Préparer votre poste

Créez une clé dédiée (avec phrase secrète) et chargez-la dans l'agent SSH :

```bash
ssh-keygen -t ed25519 -f ~/.ssh/monprojet_ed25519 -C "monprojet"
ssh-add --apple-use-keychain ~/.ssh/monprojet_ed25519   # macOS ; sous Linux : ssh-add
ssh-copy-id -i ~/.ssh/monprojet_ed25519.pub deploy@IP_OU_NOM_DU_SERVEUR
```

Déclarez les alias dans `~/.ssh/config` :

```text
Host monprojet-staging
    HostName staging.exemple.com
    User deploy
    IdentityFile ~/.ssh/monprojet_ed25519
    IdentitiesOnly yes
    StrictHostKeyChecking yes
    ServerAliveInterval 30
    ControlMaster auto
    ControlPath ~/.ssh/cm-%r@%h:%p
    ControlPersist 10m

Host monprojet-prod
    HostName prod.exemple.com
    User deploy
    IdentityFile ~/.ssh/monprojet_ed25519
    IdentitiesOnly yes
    StrictHostKeyChecking yes
```

Enregistrez l'empreinte du serveur **après l'avoir vérifiée** auprès de votre hébergeur ou sur le serveur (`ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`) :

```bash
ssh monprojet-staging 'hostname && whoami && cat /etc/os-release | head -2'
```

La connexion doit réussir **sans mot de passe ni question**. C'est exactement ce que les agents exécutent (`ssh -o BatchMode=yes`).

## 3. Disposition recommandée sur le serveur

```text
/srv/monprojet/
  releases/20260115T101500Z/   # une version par déploiement
  current -> releases/20260115T101500Z
  shared/.env                  # configuration (mode 600, hors dépôt)
```

- **Back-end Node.js :** unité `systemd` dédiée (`/etc/systemd/system/api.service`) avec `User=deploy`, `WorkingDirectory=/srv/monprojet/current`, `EnvironmentFile=/srv/monprojet/shared/.env` et `Restart=on-failure`.
- **Front-end :** fichiers statiques de `current/` servis par `nginx` ou `caddy` ; test de configuration (`nginx -t`) avant chaque rechargement.
- **Retour arrière :** repointer `current` vers la version précédente, puis `systemctl restart api` ; c'est instantané.
- **Base de données :** accès par socket local sur le serveur, ou par tunnel depuis votre poste :

```bash
ssh -N -L 5433:127.0.0.1:5432 monprojet-staging     # puis connectez-vous à localhost:5433
```

## 4. Qui fait quoi

| Agent | Sur le serveur distant | Ne fait pas |
|---|---|---|
| `developer-database` | Diagnostic du SGBD, exécution de migrations répétées en `staging`, vérifications, sauvegardes | Aucune opération destructrice ni migration en `prod` sans confirmation et sauvegarde vérifiée |
| `developer-nodejs-back` | Lecture des journaux, état des services, déploiement d'une release, redémarrage, sondes de santé | Pas de modification du schéma (revient à `developer-database`) |
| `developer-nodejs-front` | Déploiement des fichiers statiques, rechargement `nginx`, contrôle des en-têtes et du cache | Pas de modification du code serveur |

Le `manager` reste le point d'entrée : indiquez-lui l'alias et l'environnement (« sur `monprojet-staging` ») et il délègue.

## 5. Utilisation

Exemples de demandes :

- « Sur `monprojet-staging`, pourquoi le service `api` redémarre-t-il en boucle ? »
- « Déploie la build du front sur `monprojet-staging` (essai `--dry-run` d'abord). »
- « Applique les migrations sur `monprojet-staging` via un tunnel SSH, après sauvegarde. »

Pour chaque intervention, l'agent annonce l'hôte et l'environnement, présente les commandes prévues, demande votre confirmation selon l'environnement, puis rapporte les commandes exécutées et leurs résultats réellement observés.

## 6. Sécurité et bonnes pratiques

- Une clé par projet, protégée par une phrase secrète ; révoquez-la (`authorized_keys`) quand l'accès n'est plus nécessaire.
- Compte `deploy` non root, `sudo` limité à une liste de commandes.
- Secrets uniquement dans `shared/.env` (mode `600`) ou un gestionnaire de secrets ; jamais dans le dépôt, les journaux ou les arguments de commande.
- Empreinte d'hôte inconnue ou modifiée : l'agent s'arrête et vous prévient ; ne l'acceptez qu'après vérification auprès de l'hébergeur.
- Sauvegardes testées en restauration avant toute opération sur les données.
- Pour une production sensible, préférez une CI/CD qui déploie (voir `developer-nodejs-back-delivery`) et gardez SSH pour le diagnostic.

## 7. Dépannage

| Symptôme | Piste |
|---|---|
| `Permission denied (publickey)` | Clé non chargée (`ssh-add -l`), mauvaise clé dans `authorized_keys`, droits (`700` sur `.ssh`, `600` sur `authorized_keys`) |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | Serveur réinstallé ou interception : vérifiez l'empreinte avant de retirer l'ancienne ligne de `known_hosts` |
| `Host key verification failed` en `BatchMode` | Empreinte jamais enregistrée : connectez-vous une fois à la main après vérification |
| `sudo: a password is required` | La commande n'est pas dans `/etc/sudoers.d/deploy` ; ajoutez-la si elle est légitime |
| Connexion lente ou coupée | `ServerAliveInterval`, `ControlMaster` ; vérifiez le pare-feu |
| `Connection refused` | `sshd` arrêté, mauvais port, règle `ufw` |
