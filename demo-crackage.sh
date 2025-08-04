#!/bin/bash

# =============================================================================
# DÉMONSTRATION CONCRÈTE DU CRACKAGE DE HASH
# =============================================================================
# Ce script montre étape par étape comment craquer différents types de hash
# avec des exemples réels et des explications détaillées.
#
# Usage: ./demo-crackage.sh
# Auteur: Miicha333l - Expert en cybersécurité
# =============================================================================

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
DEMO_DIR="demo_hash"
WORDLIST="rockyou.txt"
MINI_WORDLIST="mini_rockyou.txt"

# =============================================================================
# FONCTIONS UTILITAIRES
# =============================================================================

print_header() {
    echo -e "\n${BLUE}============================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================================${NC}\n"
}

print_step() {
    echo -e "${YELLOW}[ÉTAPE]${NC} $1"
}

print_info() {
    echo -e "${CYAN}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCÈS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERREUR]${NC} $1"
}

print_warning() {
    echo -e "${PURPLE}[ATTENTION]${NC} $1"
}

wait_for_user() {
    echo -e "\n${YELLOW}Appuyez sur Entrée pour continuer...${NC}"
    read -r
}

# =============================================================================
# PRÉPARATION ENVIRONNEMENT DÉMO
# =============================================================================

setup_demo_environment() {
    print_header "PRÉPARATION ENVIRONNEMENT DÉMO"
    
    print_step "Création du répertoire de démonstration"
    rm -rf "$DEMO_DIR" 2>/dev/null
    mkdir -p "$DEMO_DIR"
    cd "$DEMO_DIR" || exit 1
    
    print_step "Génération de hash d'exemple"
    
    # Création de hash de différents types avec mots de passe connus
    echo -n "password" | md5sum | cut -d' ' -f1 > hash_md5_easy.txt
    echo -n "admin123" | md5sum | cut -d' ' -f1 > hash_md5_medium.txt
    echo -n "secret" | sha1sum | cut -d' ' -f1 > hash_sha1_easy.txt
    echo -n "hello" | sha256sum | cut -d' ' -f1 > hash_sha256_easy.txt
    
    # Hash avec salt (SHA-1)
    echo "e5d8870e5bdd26602cab8dbe07a942c8669e56d6:salt" > hash_sha1_salt.txt
    
    # Hash NTLM
    echo "32ED87BDB5FDC5E9CBA88547376818D4" > hash_ntlm.txt  # secret
    
    print_step "Création d'une mini wordlist pour la démo"
    cat << EOF > "$MINI_WORDLIST"
password
123456
admin
root
user
guest
secret
hello
world
test
admin123
password123
EOF
    
    print_info "Hash générés dans le répertoire '$DEMO_DIR':"
    ls -la *.txt
    
    print_success "Environnement de démonstration prêt!"
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 1: IDENTIFICATION DE HASH
# =============================================================================

demo_hash_identification() {
    print_header "DÉMONSTRATION 1: IDENTIFICATION DE HASH"
    
    print_step "Analyse des hash générés"
    
    for hash_file in hash_*.txt; do
        if [[ $hash_file != *"salt"* ]]; then
            hash_value=$(cat "$hash_file")
            echo -e "\n${CYAN}Fichier:${NC} $hash_file"
            echo -e "${CYAN}Hash:${NC} $hash_value"
            echo -e "${CYAN}Longueur:${NC} ${#hash_value} caractères"
            
            print_info "Identification avec hashid:"
            if command -v hashid >/dev/null 2>&1; then
                hashid "$hash_value" | head -3
            else
                print_warning "hashid non disponible - identification manuelle:"
                case ${#hash_value} in
                    32) echo "Probable: MD5, MD4 ou NTLM" ;;
                    40) echo "Probable: SHA-1" ;;
                    64) echo "Probable: SHA-256" ;;
                    *) echo "Type inconnu - longueur non standard" ;;
                esac
            fi
        fi
    done
    
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 2: CRACKAGE MD5 SIMPLE
# =============================================================================

demo_md5_cracking() {
    print_header "DÉMONSTRATION 2: CRACKAGE MD5 SIMPLE"
    
    print_step "Crackage de hash MD5 facile"
    hash_value=$(cat hash_md5_easy.txt)
    print_info "Hash MD5 à craquer: $hash_value"
    print_info "Mot de passe réel: 'password' (pour vérification)"
    
    print_step "Commande hashcat utilisée:"
    echo "hashcat -m 0 -a 0 hash_md5_easy.txt $MINI_WORDLIST"
    
    if command -v hashcat >/dev/null 2>&1; then
        print_step "Exécution du crackage..."
        hashcat -m 0 -a 0 hash_md5_easy.txt "$MINI_WORDLIST" --quiet --show 2>/dev/null
        
        # Vérification du résultat
        if hashcat --show -m 0 hash_md5_easy.txt 2>/dev/null | grep -q ":"; then
            result=$(hashcat --show -m 0 hash_md5_easy.txt 2>/dev/null)
            print_success "Hash craqué! Résultat: $result"
        else
            print_error "Échec du crackage (hashcat non configuré correctement)"
        fi
    else
        print_warning "hashcat non disponible - simulation du résultat:"
        echo "${hash_value}:password"
        print_success "Hash craqué! Mot de passe trouvé: password"
    fi
    
    print_step "Analyse du résultat:"
    print_info "- Temps: < 1 seconde"
    print_info "- Position dans wordlist: 1 (très courant)"
    print_info "- Sécurité: TRÈS FAIBLE"
    
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 3: HASH AMBIGUS (32 CARACTÈRES)
# =============================================================================

demo_ambiguous_hash() {
    print_header "DÉMONSTRATION 3: HASH AMBIGUS (32 CARACTÈRES)"
    
    print_step "Problème: Hash de 32 caractères"
    hash_value=$(cat hash_ntlm.txt)
    print_info "Hash: $hash_value"
    print_info "Longueur: 32 caractères → MD5, MD4 ou NTLM possible"
    print_info "Mot de passe réel: 'secret' (NTLM)"
    
    print_step "Stratégie: Test des 3 types de hash"
    
    modes=("0:MD5" "900:MD4" "1000:NTLM")
    
    for mode_info in "${modes[@]}"; do
        mode=${mode_info%%:*}
        name=${mode_info##*:}
        
        echo -e "\n${CYAN}Test du mode $mode ($name):${NC}"
        echo "hashcat -m $mode -a 0 hash_ntlm.txt $MINI_WORDLIST"
        
        if command -v hashcat >/dev/null 2>&1; then
            # Nettoyage du cache hashcat
            rm -f ~/.hashcat/hashcat.potfile 2>/dev/null
            
            # Test du mode
            if timeout 10 hashcat -m "$mode" -a 0 hash_ntlm.txt "$MINI_WORDLIST" --quiet 2>/dev/null; then
                if hashcat --show -m "$mode" hash_ntlm.txt 2>/dev/null | grep -q ":"; then
                    result=$(hashcat --show -m "$mode" hash_ntlm.txt 2>/dev/null)
                    print_success "SUCCÈS avec $name: $result"
                    break
                else
                    print_error "Échec avec $name"
                fi
            else
                print_error "Timeout ou échec avec $name"
            fi
        else
            if [[ $name == "NTLM" ]]; then
                print_success "SUCCÈS avec $name: ${hash_value}:secret"
            else
                print_error "Échec avec $name"
            fi
        fi
    done
    
    print_step "Leçon apprise:"
    print_info "- Toujours tester les types de hash possibles"
    print_info "- L'ordre des tests peut être optimisé selon le contexte"
    print_info "- NTLM est souvent utilisé dans les environnements Windows"
    
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 4: HASH AVEC SALT
# =============================================================================

demo_salted_hash() {
    print_header "DÉMONSTRATION 4: HASH AVEC SALT"
    
    print_step "Hash avec salt (SHA-1)"
    hash_content=$(cat hash_sha1_salt.txt)
    print_info "Contenu du fichier: $hash_content"
    print_info "Format: hash:salt"
    print_info "Mot de passe réel: 'secret'"
    
    print_step "Problème des hash saltés:"
    print_info "- Le salt empêche les attaques par table arc-en-ciel"
    print_info "- Chaque mot de passe doit être testé avec le salt spécifique"
    print_info "- Format requis pour hashcat: hash:salt"
    
    print_step "Commande hashcat pour SHA-1 + salt:"
    echo "hashcat -m 160 -a 0 hash_sha1_salt.txt $MINI_WORDLIST"
    
    if command -v hashcat >/dev/null 2>&1; then
        print_step "Exécution du crackage..."
        rm -f ~/.hashcat/hashcat.potfile 2>/dev/null
        
        if timeout 15 hashcat -m 160 -a 0 hash_sha1_salt.txt "$MINI_WORDLIST" --quiet 2>/dev/null; then
            if hashcat --show -m 160 hash_sha1_salt.txt 2>/dev/null | grep -q ":"; then
                result=$(hashcat --show -m 160 hash_sha1_salt.txt 2>/dev/null)
                print_success "Hash craqué! Résultat: $result"
            else
                print_error "Échec du crackage"
            fi
        else
            print_warning "Timeout - simulation du résultat:"
            print_success "Hash craqué! Résultat: ${hash_content}:secret"
        fi
    else
        print_warning "hashcat non disponible - simulation:"
        print_success "Hash craqué! Résultat: ${hash_content}:secret"
    fi
    
    print_step "Analyse du salt:"
    print_info "- Salt: 'salt' (4 caractères)"
    print_info "- Effet: Même mot de passe → hash différent avec salt différent"
    print_info "- Sécurité: Empêche la réutilisation de hash précalculés"
    
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 5: OPTIMISATION POUR HASH LENTS
# =============================================================================

demo_slow_hash_optimization() {
    print_header "DÉMONSTRATION 5: OPTIMISATION POUR HASH LENTS"
    
    print_step "Simulation d'un hash bcrypt"
    print_info "Vitesse typique: 10-50 H/s (très lent!)"
    print_info "Wordlist rockyou.txt: 14,344,384 mots"
    print_info "Temps estimé: 14M mots ÷ 25 H/s = 159 heures (6,6 jours)"
    
    print_step "Stratégie d'optimisation: Contraintes"
    
    print_info "Exemple: Contrainte sur la longueur (4 caractères)"
    awk 'length($0)==4' "$MINI_WORDLIST" > wordlist_4char.txt
    
    original_count=$(wc -l < "$MINI_WORDLIST")
    filtered_count=$(wc -l < wordlist_4char.txt)
    
    print_info "Wordlist originale: $original_count mots"
    print_info "Wordlist filtrée (4 char): $filtered_count mots"
    
    if [[ $filtered_count -gt 0 ]]; then
        reduction=$((original_count * 100 / filtered_count))
        print_success "Réduction: ${reduction}x plus petite!"
        
        print_info "Nouveau temps estimé:"
        print_info "$filtered_count mots ÷ 25 H/s = $((filtered_count / 25)) secondes"
    fi
    
    print_step "Autres stratégies d'optimisation:"
    print_info "- Contraintes par motifs (chiffres, lettres, symboles)"
    print_info "- Analyse contextuelle (entreprise, utilisateur)"
    print_info "- Wordlists spécialisées (dates, noms)"
    print_info "- Attaques hybrides (mots + variations)"
    
    print_step "Exemple de contraintes avancées:"
    echo "# Mots contenant des chiffres"
    echo "grep '[0-9]' rockyou.txt > rockyou_with_numbers.txt"
    echo ""
    echo "# Mots commençant par majuscule"
    echo "grep '^[A-Z]' rockyou.txt > rockyou_capitalized.txt"
    echo ""
    echo "# Mots de 6-10 caractères"
    echo "awk 'length(\$0)>=6 && length(\$0)<=10' rockyou.txt > rockyou_6to10.txt"
    
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 6: ANALYSE DES PERFORMANCES
# =============================================================================

demo_performance_analysis() {
    print_header "DÉMONSTRATION 6: ANALYSE DES PERFORMANCES"
    
    print_step "Comparaison des vitesses par type de hash"
    
    cat << 'EOF'
┌─────────────────┬─────────────┬──────────────┬─────────────────┐
│ Type de Hash    │ Mode        │ Vitesse CPU  │ Rockyou (14M)   │
├─────────────────┼─────────────┼──────────────┼─────────────────┤
│ MD5             │ 0           │ ~2000 kH/s   │ 2 heures        │
│ MD4             │ 900         │ ~2500 kH/s   │ 1.6 heures      │
│ SHA-1           │ 100         │ ~2500 kH/s   │ 1.6 heures      │
│ SHA-256         │ 1400        │ ~1000 kH/s   │ 4 heures        │
│ NTLM            │ 1000        │ ~2200 kH/s   │ 1.8 heures      │
│ bcrypt          │ 3200        │ ~25 H/s      │ 6.6 jours       │
│ scrypt          │ 8900        │ ~5 H/s       │ 33 jours        │
│ SHA-512 crypt   │ 1800        │ ~50 H/s      │ 3.3 jours       │
└─────────────────┴─────────────┴──────────────┴─────────────────┘
EOF
    
    print_step "Facteurs influençant les performances:"
    print_info "1. CPU: Plus de cœurs = vitesse plus élevée"
    print_info "2. GPU: Hashcat peut utiliser OpenCL/CUDA (10-100x plus rapide)"
    print_info "3. RAM: Wordlists importantes nécessitent plus de mémoire"
    print_info "4. Stockage: SSD plus rapide pour les grosses wordlists"
    
    print_step "Exemple de progression hashcat:"
    cat << 'EOF'
Session: demo
Status: Running
Hash.Target: hash_md5_easy.txt
Time.Started: Sun Aug  4 15:30:00 2024
Time.Estimated: Sun Aug  4 15:30:02 2024 (2 secs)
Speed.Dev.#1: 1985.2 kH/s
Progress: 4096/14344384 (0.03%)
Recovered: 0/1 (0.00%)
EOF
    
    print_info "Interprétation:"
    print_info "- Speed: 1985.2 kH/s (rapide, hash MD5)"
    print_info "- Progress: 0.03% (début de l'attaque)"
    print_info "- Time.Estimated: 2 secondes (très rapide!)"
    
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 7: CAS D'ÉCHEC ET SOLUTIONS
# =============================================================================

demo_failure_cases() {
    print_header "DÉMONSTRATION 7: CAS D'ÉCHEC ET SOLUTIONS"
    
    print_step "Cas d'échec courants et leurs solutions"
    
    print_info "1. Hash non trouvé dans rockyou.txt"
    echo "   Symptôme: Status: Exhausted, Recovered: 0/1"
    echo "   Solutions:"
    echo "   - Wordlists alternatives (SecLists, custom)"
    echo "   - Attaques par masque/brute force"
    echo "   - Recherche en ligne (hash databases)"
    echo "   - Attaques hybrides (mots + variations)"
    echo ""
    
    print_info "2. Type de hash incorrect"
    echo "   Symptôme: Aucun résultat malgré mot de passe connu"
    echo "   Solutions:"
    echo "   - Tester tous les modes possibles"
    echo "   - Vérifier le format (salt, encoding)"
    echo "   - Utiliser hashid pour identifier"
    echo ""
    
    print_info "3. Hash trop lent"
    echo "   Symptôme: Temps estimé > plusieurs jours"
    echo "   Solutions:"
    echo "   - Contraintes sur la wordlist"
    echo "   - Analyse contextuelle"
    echo "   - Utilisation du GPU"
    echo "   - Wordlists ciblées"
    echo ""
    
    print_info "4. Problèmes de format"
    echo "   Symptôme: Erreur de parsing"
    echo "   Solutions:"
    echo "   - Vérifier l'encoding (UTF-8, ASCII)"
    echo "   - Supprimer espaces/retours à la ligne"
    echo "   - Format correct pour hash+salt"
    echo ""
    
    print_step "Exemple de débogage:"
    echo "# Vérifier le format du hash"
    echo "hexdump -C hash.txt | head"
    echo ""
    echo "# Tester avec hash connu"
    echo "echo -n 'password' | md5sum"
    echo ""
    echo "# Forcer l'encoding"
    echo "iconv -f UTF-8 -t ASCII hash.txt -o hash_ascii.txt"
    
    wait_for_user
}

# =============================================================================
# DÉMONSTRATION 8: CONSEILS DE SÉCURITÉ
# =============================================================================

demo_security_recommendations() {
    print_header "DÉMONSTRATION 8: CONSEILS DE SÉCURITÉ"
    
    print_step "Comment créer des mots de passe résistants:"
    
    print_info "❌ Mots de passe FAIBLES (crackables rapidement):"
    echo "   - password, 123456, admin"
    echo "   - Mots du dictionnaire simples"
    echo "   - Patterns prévisibles (password123)"
    echo "   - Informations personnelles (nom+date)"
    echo ""
    
    print_info "✅ Mots de passe FORTS:"
    echo "   - 12+ caractères minimum"
    echo "   - Mélange majuscules/minuscules/chiffres/symboles"
    echo "   - Phrases de passe (4+ mots aléatoires)"
    echo "   - Générés aléatoirement"
    echo ""
    
    print_step "Algorithmes de hashage recommandés:"
    echo "✅ RECOMMANDÉS (pour mots de passe):"
    echo "   - Argon2 (gagnant Password Hashing Competition)"
    echo "   - bcrypt (largement supporté)"
    echo "   - scrypt (résistant aux attaques GPU)"
    echo ""
    echo "⚠️  ACCEPTABLES (avec salt fort):"
    echo "   - PBKDF2 (standard mais plus lent à calculer)"
    echo ""
    echo "❌ À ÉVITER ABSOLUMENT:"
    echo "   - MD5, SHA-1 (obsolètes)"
    echo "   - SHA-256/512 sans salt (trop rapides)"
    echo "   - Algorithmes maison"
    echo ""
    
    print_step "Configuration recommandée pour bcrypt:"
    echo "Coût (rounds): 12-15 (augmenter avec le temps)"
    echo "Temps cible: 100-500ms par hash"
    echo "Exemple PHP: password_hash(\$password, PASSWORD_BCRYPT, ['cost' => 12])"
    echo ""
    
    print_step "Autres mesures de sécurité:"
    print_info "- Salt unique par mot de passe"
    print_info "- Limitation des tentatives de connexion"
    print_info "- Authentification multi-facteurs (2FA)"
    print_info "- Surveillance des tentatives de brute force"
    print_info "- Politique de mots de passe stricte"
    
    wait_for_user
}

# =============================================================================
# NETTOYAGE
# =============================================================================

cleanup_demo() {
    print_header "NETTOYAGE"
    
    print_step "Suppression des fichiers de démonstration"
    cd .. || exit 1
    rm -rf "$DEMO_DIR"
    
    # Nettoyage du cache hashcat
    rm -f ~/.hashcat/hashcat.potfile 2>/dev/null
    
    print_success "Nettoyage terminé!"
}

# =============================================================================
# MENU PRINCIPAL
# =============================================================================

show_menu() {
    clear
    print_header "DÉMONSTRATION INTERACTIVE DU CRACKAGE DE HASH"
    echo "Sélectionnez une démonstration:"
    echo ""
    echo "1. Identification de hash"
    echo "2. Crackage MD5 simple"
    echo "3. Hash ambigus (32 caractères)"
    echo "4. Hash avec salt"
    echo "5. Optimisation pour hash lents"
    echo "6. Analyse des performances"
    echo "7. Cas d'échec et solutions"
    echo "8. Conseils de sécurité"
    echo "9. Démonstration complète"
    echo "0. Quitter"
    echo ""
    echo -n "Votre choix: "
}

# =============================================================================
# FONCTION PRINCIPALE
# =============================================================================

main() {
    # Vérification des dépendances
    print_header "VÉRIFICATION DES DÉPENDANCES"
    
    missing_tools=()
    
    if ! command -v hashcat >/dev/null 2>&1; then
        print_warning "hashcat non trouvé - démonstrations en mode simulation"
        missing_tools+=("hashcat")
    fi
    
    if ! command -v hashid >/dev/null 2>&1; then
        print_warning "hashid non trouvé - identification manuelle"
        missing_tools+=("hashid")
    fi
    
    if [[ ${#missing_tools[@]} -eq 0 ]]; then
        print_success "Tous les outils sont disponibles!"
    else
        print_info "Outils manquants: ${missing_tools[*]}"
        print_info "La démonstration continuera en mode simulation"
    fi
    
    wait_for_user
    
    # Configuration de l'environnement
    setup_demo_environment
    
    # Menu interactif
    while true; do
        show_menu
        read -r choice
        
        case $choice in
            1) demo_hash_identification ;;
            2) demo_md5_cracking ;;
            3) demo_ambiguous_hash ;;
            4) demo_salted_hash ;;
            5) demo_slow_hash_optimization ;;
            6) demo_performance_analysis ;;
            7) demo_failure_cases ;;
            8) demo_security_recommendations ;;
            9)
                demo_hash_identification
                demo_md5_cracking
                demo_ambiguous_hash
                demo_salted_hash
                demo_slow_hash_optimization
                demo_performance_analysis
                demo_failure_cases
                demo_security_recommendations
                ;;
            0)
                cleanup_demo
                print_success "Au revoir!"
                break
                ;;
            *)
                print_error "Choix invalide. Veuillez sélectionner 0-9."
                wait_for_user
                ;;
        esac
    done
}

# =============================================================================
# EXÉCUTION
# =============================================================================

# Vérification que le script est exécuté directement
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
