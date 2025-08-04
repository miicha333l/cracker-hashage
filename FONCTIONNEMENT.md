# 🎓 Fonctionnement du Crackage de Hash

## 📋 Table des matières
- [🔍 Principe de base](#-principe-de-base)
- [🛠️ Outils et méthodes](#️-outils-et-méthodes)
- [⚡ Types de hash et vitesses](#-types-de-hash-et-vitesses)
- [🎯 Stratégies de crackage](#-stratégies-de-crackage)
- [📊 Analyse des résultats](#-analyse-des-résultats)

## 🔍 Principe de base

### Qu'est-ce qu'un hash ?
Un **hash** est une fonction mathématique qui transforme n'importe quelle donnée en une chaîne de caractères de taille fixe.

```
Mot de passe: "password123"
        ↓ (fonction MD5)
Hash MD5: "482c811da5d5b4bc6d497ffa98491e38"
```

### Pourquoi les hash ?
- **Sécurité** : Stocker les mots de passe sans les révéler
- **Intégrité** : Vérifier qu'un fichier n'a pas été modifié
- **Authentification** : Vérifier l'identité sans connaître le secret

### Principe du crackage
Le crackage consiste à **retrouver l'entrée** qui a produit un hash donné :

```
Hash connu: "48bb6e862e54f2a795ffc4e541caed4d"
        ↓ (tester des mots)
Mot testé: "easy" → MD5 → "48bb6e862e54f2a795ffc4e541caed4d" ✅
```

## 🛠️ Outils et méthodes

### Hashcat - L'outil principal

**Hashcat** est le standard de l'industrie pour le crackage de hash :
- **GPU/CPU optimisé** : Utilise la puissance de calcul maximale
- **Multi-format** : Support de 300+ types de hash
- **Stratégies multiples** : Dictionnaire, masque, hybride

### Méthodes de crackage

#### 1. Attaque par dictionnaire
```bash
hashcat -m 0 -a 0 hash.txt rockyou.txt
```
- **Principe** : Tester chaque mot d'une liste
- **Avantage** : Rapide pour mots courants
- **Inconvénient** : Limité au contenu de la wordlist

#### 2. Attaque par masque (brute force ciblé)
```bash
hashcat -m 0 -a 3 hash.txt ?d?d?d?d?d?d
```
- **Principe** : Tester toutes les combinaisons d'un pattern
- **Exemple** : `?d?d?d?d?d?d` = 6 chiffres (000000 à 999999)
- **Avantage** : Exhaustif pour un pattern
- **Inconvénient** : Temps exponentiel

#### 3. Attaque hybride
```bash
hashcat -m 0 -a 6 hash.txt rockyou.txt ?d?d
```
- **Principe** : Mots du dictionnaire + masque
- **Exemple** : "password" + 2 chiffres = "password01", "password02"...
- **Avantage** : Combine efficacité et couverture

### Wordlists courantes

| Wordlist | Taille | Contenu | Usage |
|----------|--------|---------|--------|
| **rockyou.txt** | 14M+ mots | Mots de passe réels fuitez | Standard |
| **SecLists** | Variables | Spécialisées par contexte | Ciblé |
| **top1000** | 1000 mots | Plus courants | Test rapide |

## ⚡ Types de hash et vitesses

### Classification par vitesse

#### 🚀 Hash rapides (kH/s)
Ces hash sont **conçus pour être rapides** → vulnérables au brute force

| Type | Vitesse CPU | Usage | Sécurité |
|------|-------------|-------|----------|
| **MD5** | ~2000 kH/s | Obsolète | ❌ Faible |
| **SHA-1** | ~2500 kH/s | Git, ancien | ⚠️ Faible |
| **SHA-256** | ~2000 kH/s | Bitcoin, moderne | ⚠️ Moyenne |
| **NTLM** | ~2200 kH/s | Windows | ❌ Faible |

#### 🐌 Hash lents (H/s)
Ces hash sont **conçus pour être lents** → résistants au brute force

| Type | Vitesse CPU | Usage | Sécurité |
|------|-------------|-------|----------|
| **bcrypt** | ~10-50 H/s | Applications web | ✅ Élevée |
| **scrypt** | ~1-10 H/s | Crypto-monnaies | ✅ Élevée |
| **Argon2** | ~1-5 H/s | Moderne, recommandé | ✅ Très élevée |

### Exemple concret de différence

```bash
# Hash MD5 rapide
echo "password" | md5sum
# Temps: 0.001 seconde

# Hash bcrypt lent (12 rounds)
htpasswd -bnBC 12 "" password
# Temps: ~0.3 seconde (300x plus lent!)
```

**Impact sur le crackage :**
- **MD5** : 2000 tentatives/seconde = rockyou.txt en 2 heures
- **bcrypt** : 10 tentatives/seconde = rockyou.txt en 16+ jours

## 🎯 Stratégies de crackage

### Stratégie progressive

#### 1. Identification
```bash
# Identifier le type de hash
hashid "48bb6e862e54f2a795ffc4e541caed4d"
# Résultat: MD5 probable

# Analyser la longueur
echo "48bb6e862e54f2a795ffc4e541caed4d" | wc -c
# 33 caractères (32 + newline) → MD5, MD4 ou NTLM
```

#### 2. Test rapide
```bash
# Commencer par les mots les plus courants
head -100 rockyou.txt > top100.txt
hashcat -m 0 -a 0 hash.txt top100.txt
```

#### 3. Escalade progressive
```bash
# Si échec, wordlists plus grandes
wordlists=("top100.txt" "top1000.txt" "rockyou.txt")
for wordlist in "${wordlists[@]}"; do
    hashcat -m 0 -a 0 hash.txt "$wordlist"
done
```

### Optimisations spécifiques

#### Hash lents → Contraintes
```bash
# bcrypt avec contrainte 4 caractères
awk 'length($0)==4' rockyou.txt > rockyou_4char.txt
# Réduction: 14M → 18K mots (780x plus petit!)
```

#### Hash ambigus → Test multiple
```bash
# 32 caractères = MD5, MD4 ou NTLM ?
modes="0 900 1000"  # MD5, MD4, NTLM
for mode in $modes; do
    hashcat -m $mode -a 0 hash.txt rockyou.txt
done
```

#### Hash avec salt → Format spécial
```bash
# Format requis: hash:salt
echo "e5d8870e5bdd26602cab8dbe07a942c8669e56d6:salt" > hash.txt
hashcat -m 160 -a 0 hash.txt rockyou.txt  # SHA-1 + salt
```

## 📊 Analyse des résultats

### Métriques importantes

#### Vitesse (H/s ou kH/s)
- **kH/s** : Milliers de hash/seconde (rapide)
- **H/s** : Hash/seconde (lent)
- **Indicateur** : Plus c'est rapide, moins c'est sécurisé

#### Progression
```bash
Progress: 176128/14344384 (1.23%)
# 176,128 mots testés sur 14,344,384 total
# Position dans rockyou.txt = popularité du mot de passe
```

#### Temps estimé
```bash
Time.Estimated: Mon Aug 4 22:07:43 2025 (27 mins, 8 secs)
# Estimation basée sur la vitesse actuelle
# Peut changer selon la complexité des mots
```

### Interprétation des résultats

#### Succès rapide (< 1% rockyou)
```
Progress: 4096/14344384 (0.03%)
Result: password123
```
**Analyse** : Mot de passe très faible, dans le top des plus courants

#### Succès tardif (> 30% rockyou)
```
Progress: 5242880/14344384 (36.55%)
Result: n63umy8lkf4i
```
**Analyse** : Mot de passe généré/complexe mais présent dans les fuites

#### Échec complet
```
Status: Exhausted
Progress: 14344384/14344384 (100.00%)
Recovered: 0/1 (0.00%)
```
**Analyse** : Mot de passe unique, fort, ou type de hash incorrect

### Leçons pratiques

#### Sécurité des mots de passe
- **Position < 1%** : Extrêmement faible
- **Position < 10%** : Faible
- **Position > 50%** : Acceptable
- **Absent de rockyou** : Fort (si assez long)

#### Choix de l'algorithme
- **MD5/SHA-1** : À éviter absolument
- **SHA-256** : OK pour l'intégrité, pas pour les mots de passe
- **bcrypt/scrypt/Argon2** : Recommandés pour les mots de passe

---

*Guide technique basé sur l'expérience pratique de crackage*  
*Auteur: Miicha333l*
