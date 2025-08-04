# 🔧 Problèmes Rencontrés et Solutions

## Table des matières
- [⚠️ Problèmes courants](#️-problèmes-courants)
- [🛠️ Solutions détaillées](#️-solutions-détaillées)
- [🎯 Conseils de dépannage](#-conseils-de-dépannage)
- [📝 Journal des erreurs](#-journal-des-erreurs)

## ⚠️ Problèmes courants

### 1. John the Ripper - Version limitée

**🔴 Problème rencontré:**
```bash
john --format=raw-md5 hash.txt --wordlist=rockyou.txt
# Erreur: "Unknown ciphertext format name requested"

john --version
# Erreur: "Unknown option: --version"
```

**🔍 Diagnostic:**
- Version Ubuntu dépouillée sans formats modernes
- Syntaxe obsolète
- Formats MD5/SHA non supportés correctement

**✅ Solution appliquée:**
```bash
# Abandon de John au profit de hashcat
hashcat -m 0 -a 0 hash.txt rockyou.txt
```

**📊 Résultat:**
- Crackage réussi avec hashcat
- Performances supérieures (2000+ kH/s vs échec total)

---

### 2. Identification ambiguë des hash 32 caractères

**🔴 Problème rencontré:**
```bash
hashid "1DFECA0C002AE40B8619ECF94819CC1B"
# Résultats multiples: MD5, MD4, NTLM, etc.

hashcat -m 0 hash.txt rockyou.txt
# Status: Exhausted (MD5 échoué)
```

**🔍 Diagnostic:**
- MD5, MD4, NTLM ont tous 32 caractères
- Identification automatique insuffisante
- Test nécessaire de multiples modes

**✅ Solution appliquée:**
```bash
# Test systématique dans l'ordre de probabilité
hashcat -m 0 hash.txt rockyou.txt    # MD5 - Échec
hashcat -m 900 hash.txt rockyou.txt  # MD4 - Échec  
hashcat -m 1000 hash.txt rockyou.txt # NTLM - ✅ Succès!
```

**📊 Résultat:**
- Hash NTLM identifié: `n63umy8lkf4i`
- Temps de crackage: 2 secondes
- Position dans rockyou: 36.55%

---

### 3. Haches lents - Temps prohibitifs

**🔴 Problème rencontré:**
```bash
hashcat -m 3200 hash.txt rockyou.txt
# Time Estimated: 14 days, 2 hours
# Speed: 12 H/s (au lieu de kH/s)
```

**🔍 Diagnostic:**
- bcrypt conçu pour être lent (sécurité par design)
- 14+ jours avec rockyou.txt complet impraticable
- Besoin d'optimisation stratégique

**✅ Solutions appliquées:**

#### Solution 1: Contrainte de longueur
```bash
# Réduction à 4 caractères seulement
awk 'length($0)==4' rockyou.txt > rockyou_4char.txt
# Résultat: 18,152 mots au lieu de 14,344,384

hashcat -m 3200 hash.txt rockyou_4char.txt
# Time Estimated: 27 minutes au lieu de 14 jours
```

#### Solution 2: Wordlist courte
```bash
head -1000 rockyou.txt > top1000.txt
hashcat -m 1800 hash.txt top1000.txt
```

**📊 Résultats:**
- bcrypt: `bleh` cracké en 1 minute (contrainte 4 chars)
- SHA-512 crypt: `waka99` cracké avec top1000
- Optimisation: 20,000x plus rapide!

---

### 4. Hash absent de rockyou.txt

**🔴 Problème rencontré:**
```bash
hashcat -m 0 hash.txt rockyou.txt
# Status: Exhausted
# Progress: 14344384/14344384 (100.00%)
# Recovered: 0/1 (0.00%)
```

**🔍 Diagnostic:**
- Mot de passe unique/personnalisé
- Non présent dans wordlist standard
- Besoin d'approche alternative

**✅ Solutions appliquées:**

#### Solution 1: Recherche en ligne
```bash
# Recherche communautaire sur forums/sites
"279412f945939ba78ce0758d3fd83daa" site:stackoverflow.com
```

#### Solution 2: Types de hash alternatifs
```bash
# Test MD4 au lieu de MD5
hashcat -m 900 hash.txt rockyou.txt
```

**📊 Résultat:**
- Hash MD4 identifié via recherche: `Eternity22`
- Leçon: Ne pas abandonner, essayer d'autres approches

---

### 5. Hash avec salt - Format incorrect

**🔴 Problème rencontré:**
```bash
hashcat -m 100 hash.txt rockyou.txt
# Status: Exhausted (SHA-1 simple échoué)

# Hash: e5d8870e5bdd26602cab8dbe07a942c8669e56d6
```

**🔍 Diagnostic:**
- Hash SHA-1 avec salt non détecté
- Mode 100 (SHA-1 simple) au lieu de 160 (SHA-1+salt)
- Format de fichier incorrect

**✅ Solution appliquée:**
```bash
# Format requis pour hash salté
echo "e5d8870e5bdd26602cab8dbe07a942c8669e56d6:SALT_VALUE" > hash.txt

# Mode correct pour SHA-1 avec salt
hashcat -m 160 hash.txt rockyou.txt
```

**📊 Résultat:**
- Hash cracké: `481616481616`
- Leçon critique: Le format et le mode comptent énormément

---

## 🛠️ Solutions détaillées

### Stratégie de diagnostic systématique

1. **Identification multiple**
```bash
# Ne jamais se fier à un seul outil
hashid hash_value
echo "hash_value" | wc -c  # Vérifier longueur
```

2. **Test progressif des modes**
```bash
# Pour 32 caractères, tester dans l'ordre
modes="0 900 1000"  # MD5, MD4, NTLM
for mode in $modes; do
    hashcat -m $mode hash.txt wordlist.txt --quiet
done
```

3. **Optimisation adaptative**
```bash
# Hash lents: commencer petit
wordlists="common.txt top100.txt top1000.txt rockyou.txt"
for wordlist in $wordlists; do
    timeout 300 hashcat -m $mode hash.txt $wordlist
done
```

### Gestion des échecs

1. **Documentation systématique**
```bash
# Toujours logger les tentatives
echo "$(date): Mode $mode - Status: Failed" >> attempts.log
```

2. **Alternatives prêtes**
```bash
# Avoir plusieurs approches
if ! crack_wordlist; then
    if ! crack_online_search; then
        crack_mask_attack
    fi
fi
```

## 🎯 Conseils de dépannage

### Avant de commencer
- ✅ Vérifier les dépendances (`hashcat --version`)
- ✅ Télécharger rockyou.txt complet
- ✅ Créer wordlists dérivées (top1000, etc.)
- ✅ Préparer l'espace disque pour les résultats

### Pendant le crackage
- ✅ Surveiller la vitesse (kH/s vs H/s)
- ✅ Vérifier les estimations de temps
- ✅ Interrompre si > 24h estimé
- ✅ Tester d'autres modes en parallèle

### Après échec
- ✅ Documenter le mode et wordlist testés
- ✅ Rechercher en ligne avant d'abandonner
- ✅ Vérifier le format (salt, encodage)
- ✅ Considérer d'autres outils (John, autres)

## 📝 Journal des erreurs

### Session 1 - Niveau 1
```
Hash #1: 48bb6e862e54f2a795ffc4e541caed4d
- Mode 0 (MD5): ✅ Succès - "easy" - <1s
- Aucun problème

Hash #2: CBFDAC6008F9CAB4083784CBD1874F76618D2A97  
- Mode 100 (SHA-1): ✅ Succès - "password123" - <1s
- Aucun problème

Hash #3: 1C8BFE8F801D79745C4631D09FFF36C82AA37FC4CCE4FC946683D7B336B63032
- Mode 1400 (SHA-256): ✅ Succès - "letmein" - <1s
- Aucun problème

Hash #4: $2a$12$Dwt1BZj6pcyc3Dy1FWZ5ieeUznr71EeNkJkUlypTsgbX1H68wsRom
- Mode 3200 (bcrypt): ❌ Échec initial - 14+ jours estimé
- Mode 3200 + rockyou_4char.txt: ✅ Succès - "bleh" - 1 min
- Problème: Temps prohibitif résolu par contrainte

Hash #5: 279412f945939ba78ce0758d3fd83daa
- Mode 0 (MD5): ❌ Échec - Exhausted
- Recherche en ligne: ✅ Succès - "Eternity22" (MD4)
- Problème: Hash absent de rockyou.txt
```

### Session 2 - Niveau 2
```
Hash #6: F09EDCB1FCEFC6DFB23DC3505A882655FF77375ED8AA2D1C13F640FCCC2D0C85
- Mode 1400 (SHA-256): ✅ Succès - "paule" - <1s
- Aucun problème

Hash #7: 1DFECA0C002AE40B8619ECF94819CC1B
- Mode 0 (MD5): ❌ Échec - Exhausted  
- Mode 1000 (NTLM): ✅ Succès - "n63umy8lkf4i" - 2s
- Problème: Mauvaise identification initiale

Hash #8: $6$aReallyHardSalt$6WKUTqzq.UQQmrm0p/T7MPpMbGNnzXPMAXi4bJMl9be.cfi3/qxIf.hsGpS41BqMhSrHVXgMpdjS6xeKZAs02.
- Mode 1800 (SHA-512 crypt): ✅ Succès - "waka99"
- Stratégie: top1000.txt efficace

Hash #9: e5d8870e5bdd26602cab8dbe07a942c8669e56d6
- Mode 100 (SHA-1): ❌ Échec - Exhausted
- Mode 160 (SHA-1+salt): ✅ Succès - "481616481616"
- Problème: Format de hash avec salt non détecté
```

### Statistiques finales
- **Total hash**: 9/9 crackés (100%)
- **Échecs initiaux**: 4/9 (44.4%)
- **Résolutions**: 4/4 via optimisation/recherche
- **Temps moyen**: <2 minutes par hash (optimisé)
- **Principal défi**: Hashes lents et formats spéciaux

---

*Documentation créée suite à l'expérience pratique de crackage*  
*Auteur: Miicha333l*
