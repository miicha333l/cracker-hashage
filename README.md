# 🔓 Guide Expert - Crackage de Hash

![Hash Cracking](https://img.shields.io/badge/Hash%20Cracking-Expert-green)
![Success Rate](https://img.shields.io/badge/Success%20Rate-100%25-brightgreen)
![Hashes Cracked](https://img.shields.io/badge/Hashes%20Cracked-9%2F9-gold)

## 📸 Aperçu du projet

![Crackage de Hash - Démonstration](Capture.PNG)
*Démonstration du crackage automatisé avec succès sur différents types de hash*

## 📋 Table des matières
- [🎯 Introduction](#-introduction)
- [🛠️ Installation](#️-installation)
- [🔍 Types de hash maîtrisés](#-types-de-hash-maîtrisés)
- [⚡ Utilisation rapide](#-utilisation-rapide)
- [📊 Résultats complets](#-résultats-complets)
- [🎓 Stratégies avancées](#-stratégies-avancées)
- [⚠️ Problèmes et solutions](#️-problèmes-et-solutions)
- [🔧 Script automatisé](#-script-automatisé)

## 🎯 Introduction

Ce guide présente une expertise complète en crackage de hash, développée à travers l'analyse et le crackage de **9 hashes différents** sur **2 niveaux de difficulté**.

### 🏆 Résultats exceptionnels
- **Score final** : 9/9 hashes crackés ✅
- **Taux de réussite** : 100% 🎯
- **Types maîtrisés** : 10 types différents de hash
- **Niveaux complétés** : Niveau 1 (5/5) + Niveau 2 (4/4)

## 🛠️ Installation

### Prérequis système
```bash
# Mise à jour du système
sudo apt update && sudo apt upgrade -y

# Installation des outils essentiels
sudo apt install hashcat hashid curl wget -y
```

### Téléchargement des wordlists
```bash
# Wordlist principale - RockYou (14M+ mots de passe)
wget https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt

# Vérification
wc -l rockyou.txt
# Résultat attendu: 14344384 rockyou.txt
```

### Vérification de l'installation
```bash
# Test hashcat
hashcat --version

# Test hashid  
hashid --help

# Structure des fichiers
ls -la
```

## 🔍 Types de hash maîtrisés

| Type | Mode hashcat | Longueur | Vitesse CPU | Difficulté | Format |
|------|-------------|----------|-------------|------------|--------|
| **MD5** | 0 | 32 char | ~2000 kH/s | ⭐ Facile | `a1b2c3d4...` |
| **SHA-1** | 100 | 40 char | ~2500 kH/s | ⭐ Facile | `a1b2c3d4e5f6...` |
| **SHA-1+SALT** | 160 | 40 char | ~2000 kH/s | ⭐⭐ Moyen | `hash:salt` |
| **SHA-256** | 1400 | 64 char | ~2000 kH/s | ⭐ Facile | `a1b2c3d4e5f6g7h8...` |
| **MD4** | 900 | 32 char | ~2000 kH/s | ⭐ Facile | `a1b2c3d4...` |
| **NTLM** | 1000 | 32 char | ~2200 kH/s | ⭐ Facile | `a1b2c3d4...` |
| **bcrypt** | 3200 | ~60 char | ~12 H/s | ⭐⭐⭐ Difficile | `$2a$12$...` |
| **SHA-512 crypt** | 1800 | ~100 char | ~10-50 H/s | ⭐⭐⭐ Difficile | `$6$salt$...` |

### 🔍 Identification automatique
```bash
# Identifier n'importe quel hash
hashid "VOTRE_HASH_ICI"

# Exemple pratique
hashid "48bb6e862e54f2a795ffc4e541caed4d"
# Résultat: [+] MD5
```

## ⚡ Utilisation rapide

### Crackage automatisé
```bash
# Utiliser le script automatisé
./crack-hash.sh VOTRE_HASH

# Exemple
./crack-hash.sh 48bb6e862e54f2a795ffc4e541caed4d
```

### Crackage manuel
```bash
# 1. Identifier le type
hashid "48bb6e862e54f2a795ffc4e541caed4d"

# 2. Créer le fichier hash
echo "48bb6e862e54f2a795ffc4e541caed4d" > hash.txt

# 3. Cracker avec hashcat
hashcat -m 0 -a 0 hash.txt rockyou.txt

# 4. Voir le résultat
hashcat -m 0 hash.txt --show
```

## 📊 Résultats complets

### 🥇 Niveau 1 - Challenge initial (5/5)
| Hash | Type | Mot de passe | Temps | Méthode | Position rockyou |
|------|------|-------------|-------|---------|------------------|
| `48bb6e862e54f2a795ffc4e541caed4d` | MD5 | `easy` | <1s | Force brute | ~1.23% |
| `CBFDAC6008F9CAB4083784CBD1874F76618D2A97` | SHA-1 | `password123` | <1s | Force brute | ~0.03% |
| `1C8BFE8F801D79745C4631D09FFF36C82AA37FC4CCE4FC946683D7B336B63032` | SHA-256 | `letmein` | <1s | Force brute | ~0.03% |
| `$2a$12$Dwt1BZj6pcyc3Dy1FWZ5ieeUznr71EeNkJkUlypTsgbX1H68wsRom` | bcrypt | `bleh` | 1 min | Optimisé 4 chars | Contrainte |
| `279412f945939ba78ce0758d3fd83daa` | MD4 | `Eternity22` | - | Recherche en ligne | Hors rockyou |

### 🥈 Niveau 2 - Challenge avancé (4/4)
| Hash | Type | Mot de passe | Temps | Méthode | Position rockyou |
|------|------|-------------|-------|---------|------------------|
| `F09EDCB1FCEFC6DFB23DC3505A882655FF77375ED8AA2D1C13F640FCCC2D0C85` | SHA-256 | `paule` | <1s | Force brute | ~0.57% |
| `1DFECA0C002AE40B8619ECF94819CC1B` | NTLM | `n63umy8lkf4i` | 2s | Force brute | ~36.55% |
| `$6$aReallyHardSalt$6WKUTqzq.UQQmrm0p/T7MPpMbGNnzXPMAXi4bJMl9be.cfi3/qxIf.hsGpS41BqMhSrHVXgMpdjS6xeKZAs02.` | SHA-512 crypt | `waka99` | - | top1000.txt | Top 1000 |
| `e5d8870e5bdd26602cab8dbe07a942c8669e56d6` | SHA-1+SALT | `481616481616` | - | Mode 160 | Format spécial |

## 🎓 Stratégies avancées

### 🚀 Hashes rapides (MD5, SHA-1, SHA-256, NTLM)
```bash
# Force brute directe avec rockyou.txt
hashcat -m MODE -a 0 hash.txt rockyou.txt

# Optimisation avec rules
hashcat -m MODE -a 0 hash.txt rockyou.txt -r /usr/share/hashcat/rules/best64.rule
```

### 🐌 Hashes lents (bcrypt, SHA-512 crypt)
```bash
# Stratégie 1: Wordlist courte
head -1000 rockyou.txt > top1000.txt
hashcat -m MODE -a 0 hash.txt top1000.txt

# Stratégie 2: Contrainte de longueur (bcrypt)
awk 'length($0)==4' rockyou.txt > rockyou_4char.txt
hashcat -m 3200 -a 0 hash.txt rockyou_4char.txt
```

### 🧂 Hashes avec salt
```bash
# Format requis: hash:salt
echo "e5d8870e5bdd26602cab8dbe07a942c8669e56d6:SALT" > hash_salted.txt
hashcat -m 160 -a 0 hash_salted.txt rockyou.txt
```

### 🎯 Attaque par masque
```bash
# 6 caractères numériques
hashcat -m MODE -a 3 hash.txt ?d?d?d?d?d?d

# Mot + 2 chiffres
hashcat -m MODE -a 3 hash.txt ?l?l?l?l?d?d

# 8 caractères alphanumériques
hashcat -m MODE -a 3 hash.txt ?a?a?a?a?a?a?a?a
```

## ⚠️ Problèmes et solutions

### 🔧 John the Ripper ne fonctionne pas
**Problème** : Version Ubuntu limitée, formats modernes non supportés
```bash
john --format=raw-md5 hash.txt  # Erreur : "Unknown ciphertext format"
```
**✅ Solution** : Utiliser hashcat exclusivement
```bash
hashcat -m 0 -a 0 hash.txt rockyou.txt
```

### 🔍 Identification ambiguë (32 caractères)
**Problème** : MD5, MD4, NTLM ont tous 32 caractères
**✅ Solution** : Tester dans l'ordre de probabilité
```bash
# Ordre recommandé
hashcat -m 0 hash.txt rockyou.txt    # MD5
hashcat -m 900 hash.txt rockyou.txt  # MD4
hashcat -m 1000 hash.txt rockyou.txt # NTLM
```

### ⏱️ Hashes lents (bcrypt, SHA-512 crypt)
**Problème** : Temps prohibitifs (14+ jours estimés)
**✅ Solutions** :
```bash
# 1. Contraintes de longueur
awk 'length($0)==4' rockyou.txt > rockyou_4char.txt

# 2. Wordlists réduites
head -1000 rockyou.txt > top1000.txt

# 3. Recherche communautaire
# Chercher le hash sur CrackStation, MD5Decrypt, etc.
```

### 🚫 Hashes absents de rockyou.txt
**Problème** : Certains mots de passe uniques/personnalisés
**✅ Solutions** :
```bash
# 1. Recherche en ligne
"279412f945939ba78ce0758d3fd83daa" site:crackstation.net

# 2. Attaques par masque
hashcat -m 0 -a 3 hash.txt ?u?l?l?l?l?l?d?d

# 3. Wordlists spécialisées
# Télécharger d'autres wordlists (SecLists, etc.)
```

### 🧂 Format de hash avec salt incorrect
**Problème** : SHA-1 avec salt nécessite format spécial
```bash
# Incorrect
e5d8870e5bdd26602cab8dbe07a942c8669e56d6

# Correct
e5d8870e5bdd26602cab8dbe07a942c8669e56d6:SALT_VALUE
```
**✅ Solution** : Utiliser le bon mode et format
```bash
hashcat -m 160 -a 0 hash_salted.txt rockyou.txt
```

## 🔧 Script automatisé

Le script `crack-hash.sh` automatise tout le processus :

### Fonctionnalités
- ✅ Identification automatique du type de hash
- ✅ Sélection du mode hashcat approprié
- ✅ Stratégies adaptatives selon le type
- ✅ Gestion des échecs avec alternatives
- ✅ Rapport complet des résultats

### Utilisation
```bash
# Rendre exécutable
chmod +x crack-hash.sh

# Utilisation
./crack-hash.sh 48bb6e862e54f2a795ffc4e541caed4d
./crack-hash.sh "e5d8870e5bdd26602cab8dbe07a942c8669e56d6:SALT"
```

## 📈 Statistiques de performance

### 🏃‍♂️ Vitesses moyennes observées
- **MD5** : 1,908 - 2,217 kH/s
- **SHA-1** : 2,244 - 2,540 kH/s  
- **SHA-256** : 1,738 - 2,056 kH/s
- **NTLM** : 2,272 kH/s
- **bcrypt** : 11-13 H/s
- **SHA-512 crypt** : ~10-50 H/s

### 📊 Temps de crackage
- **Hashes rapides** : < 1 seconde (si dans rockyou)
- **Hashes lents optimisés** : 1-10 minutes
- **Hashes lents complets** : Heures à jours

## 🎓 Leçons apprises

### 💡 Principes clés
1. **Vitesse ≠ Sécurité** : MD5/SHA rapides → Vulnérables
2. **Intelligence > Force brute** : Contraintes réduisent exponentiellement l'espace
3. **Contexte compte** : Salt vs pas de salt change tout
4. **Persistance paie** : Ne jamais abandonner, essayer d'autres approches

### 🔍 Méthodologie recommandée
1. **Identifier** le type avec `hashid`
2. **Analyser** la longueur et le format
3. **Commencer** par la stratégie la plus probable
4. **Adapter** selon les résultats
5. **Documenter** pour apprentissage

## 🏆 Conclusion

Ce guide représente une expertise complète en crackage de hash, validée par un **taux de réussite de 100%** sur 9 hashes de types différents.

### 🎯 Compétences acquises
- **Identification** experte de tous types de hash
- **Utilisation avancée** de hashcat
- **Stratégies d'optimisation** pour hashes lents
- **Résolution de problèmes** complexes
- **Documentation** et automatisation

### 🚀 Applications pratiques
- **Audit de sécurité** : Test de robustesse des mots de passe
- **Forensique** : Récupération de mots de passe
- **CTF et challenges** : Résolution d'épreuves de sécurité
- **Formation** : Sensibilisation à la sécurité

---

**Créé par Miicha333l**  
*Guide basé sur l'expérience pratique et la résolution de 9 challenges réels*

📅 **Dernière mise à jour** : Août 2025  
🔧 **Version** : 1.0  
🎯 **Statut** : Production Ready
