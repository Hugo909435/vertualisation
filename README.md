# TP Packer — Découverte et mise en œuvre

## Questions théoriques

### 1.1 — Qu'est-ce que Packer ?

HashiCorp Packer est un outil open-source qui permet de **créer automatiquement des images de machines virtuelles** (ou de conteneurs) à partir d'un simple fichier de configuration. Il s'inscrit dans la catégorie des outils d'**Infrastructure as Code (IaC)**, au même titre que Terraform ou Ansible, mais son rôle est spécifique : produire des *artefacts* sous forme d'images prêtes à l'emploi (fichiers `.box` pour Vagrant, AMI pour AWS, OVA pour VMware, etc.).

Le problème concret qu'il résout : sans Packer, chaque développeur ou ops configure sa VM à la main, ce qui entraîne des **environnements hétérogènes et non reproductibles** ("ça marche sur ma machine"). Packer industrialise la création d'images en la rendant **automatique, versionnable et identique** à chaque exécution.

---

### 1.2 — Le concept d'image immuable

Une image immuable est une bonne pratique car elle garantit que l'environnement d'exécution ne **dérive jamais** de son état initial. Si une mise à jour ou une correction est nécessaire, on ne modifie pas la VM en production : on reconstruit une nouvelle image depuis zéro et on redéploie. Cela élimine les problèmes de *configuration drift* (dérive progressive de la configuration).

**Exemple concret :** imagine qu'un ops applique manuellement un patch de sécurité sur une VM de production un vendredi soir, sans le documenter. Le lendemain, une autre VM déployée depuis l'ancienne image n'a pas ce patch. Si une faille est exploitée sur cette seconde VM, il est difficile de comprendre pourquoi les deux environnements se comportent différemment. Avec une infrastructure immuable, le patch aurait été intégré à l'image Packer, versionné dans Git, et **toutes les VMs déployées auraient été identiques**.

---

### 1.3 — Cas d'usage de Packer

| Scénario | Packer ? | Justification |
|---|---|---|
| Standardiser une image de base pour toute une équipe de développeurs | **Oui** | C'est exactement le cas d'usage principal de Packer : produire une image de référence identique pour tous. |
| Démarrer rapidement une VM de test et l'arrêter après utilisation | **Non** | C'est le rôle de Vagrant : gérer le cycle de vie (start/stop) d'une VM existante. Packer crée l'image, Vagrant l'utilise. |
| Générer une AMI AWS prête à l'emploi pour un déploiement cloud | **Oui** | Packer supporte nativement le builder AWS et peut produire des AMI préconfigurées. |
| Configurer dynamiquement une VM en cours d'exécution | **Non** | C'est le rôle d'Ansible, Chef ou Puppet. Packer configure au moment du *build*, pas à chaud. |
| Reproduire identiquement un environnement de CI/CD sur plusieurs OS | **Oui** | Packer peut cibler VirtualBox, VMware, AWS, GCP en parallèle depuis un même template. |

---

## Installation

### Méthode utilisée (apt — HashiCorp repository)

```bash
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install packer
```

### Vérification

```bash
packer --version
# Résultat : 1.10.x ou supérieur

packer plugins installed
```

---

## Structure du projet

```
packer-tp/
├── README.md
├── packer-debian/
│   ├── debian12.pkr.hcl       # Template principal Debian 12
│   ├── http/
│   │   └── preseed.cfg        # Réponses automatisées installateur Debian
│   └── scripts/
│       └── setup.sh           # Script de post-installation

```

---

## Build Debian 12

### Commandes

```bash
cd packer-debian/

# 1. Initialiser les plugins
packer init debian12.pkr.hcl

# 2. Valider la syntaxe
packer validate debian12.pkr.hcl

# 3. Lancer le build (15 à 25 minutes)
packer build debian12.pkr.hcl

# 4. Vérifier le résultat
ls -lh *.box

# 5. Enregistrer dans Vagrant
vagrant box add aukfood/debian12 debian12-base.box
vagrant box list

# 6. Tester
mkdir test-box && cd test-box
vagrant init aukfood/debian12
vagrant up && vagrant ssh
```

---

## Build Windows Server 2022

### Commandes

```bash
cd packer-windows/

packer init windows2022.pkr.hcl
packer validate windows2022.pkr.hcl
packer build windows2022.pkr.hcl

# Enregistrer dans Vagrant
vagrant box add aukfood/windows2022 windows2022-base.box

# Test
mkdir test-win && cd test-win
vagrant init aukfood/windows2022
vagrant up
```

> ⚠️ Le build Windows peut prendre entre 30 et 60 minutes. L'ISO pèse ~5 Go.
