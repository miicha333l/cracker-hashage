#!/bin/bash

# 🔓 Script automatisé de crackage de hash
# Auteur: Miicha333l
# Version: 1.0
# Description: Identification et crackage automatique de hash avec stratégies adaptatives

set -e

# ============================================================================
# CONFIGURATION ET VARIABLES
# ============================================================================

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

# Variables globales
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMP_DIR="${SCRIPT_DIR}/temp"
WORDLIST_DIR="${SCRIPT_DIR}/wordlists"
RESULTS_DIR="${SCRIPT_DIR}/results"

# Fichiers de travail
ROCKYOU_FILE="${WORDLIST_DIR}/rockyou.txt"
TOP1000_FILE="${WORDLIST_DIR}/top1000.txt"
TOP100_FILE="${WORDLIST_DIR}/top100.txt"
COMMON_FILE="${WORDLIST_DIR}/common_passwords.txt"

# ============================================================================
# FONCTIONS D'AFFICHAGE
# ============================================================================

print_header() {
    clear
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║                 🔓 CRACKAGE DE HASH AUTOMATISÉ               ║"
    echo "║                        Version 1.0                           ║"
    echo "║                    Auteur: Miicha333l                            ║"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}\n"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${CYAN}ℹ️  $1${NC}"
}

print_progress() {
    echo -e "${MAGENTA}🔄 $1${NC}"
}

print_separator() {
    echo -e "${BLUE}────────────────────────────────────────────────────────────────${NC}"
}

# ============================================================================
# FONCTIONS D'INITIALISATION
# ============================================================================

create_directories() {
    mkdir -p "$TEMP_DIR" "$WORDLIST_DIR" "$RESULTS_DIR"
}

check_dependencies() {
    print_info "Vérification des dépendances..."
    
    local missing_deps=()
    
    if ! command -v hashcat &> /dev/null; then
        missing_deps+=("hashcat")
    fi
    
    if ! command -v hashid &> /dev/null; then
        missing_deps+=("hashid")
    fi
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_error "Dépendances manquantes: ${missing_deps[*]}"
        echo -e "\n${YELLOW}Installation requise:${NC}"
        echo "sudo apt update && sudo apt install ${missing_deps[*]}"
        exit 1
    fi
    
    print_success "Toutes les dépendances sont présentes"
}

setup_wordlists() {
    print_info "Configuration des wordlists..."
    
    # Vérifier rockyou.txt
    if [ ! -f "$ROCKYOU_FILE" ]; then
        print_warning "rockyou.txt non trouvé"
        echo -e "\n${YELLOW}Téléchargement automatique:${NC}"
        echo "wget -O \"$ROCKYOU_FILE\" https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt"
        
        read -p "Télécharger maintenant? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            wget -O "$ROCKYOU_FILE" https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt
        else
            print_error "rockyou.txt requis pour le fonctionnement"
            exit 1
        fi
    fi
    
    # Créer wordlists dérivées
    if [ ! -f "$TOP1000_FILE" ]; then
        print_info "Création de top1000.txt..."
        head -1000 "$ROCKYOU_FILE" > "$TOP1000_FILE"
    fi
    
    if [ ! -f "$TOP100_FILE" ]; then
        print_info "Création de top100.txt..."
        head -100 "$ROCKYOU_FILE" > "$TOP100_FILE"
    fi
    
    # Créer liste de mots de passe communs
    if [ ! -f "$COMMON_FILE" ]; then
        cat > "$COMMON_FILE" << 'EOF'
password
admin
123456
qwerty
letmein
welcome
monkey
dragon
master
login
pass
test
guest
user
root
administrator
EOF
    fi
    
    print_success "Wordlists configurées"
}

# ============================================================================
# FONCTIONS D'IDENTIFICATION
# ============================================================================

identify_hash() {
    local hash=$1
    print_info "Identification du hash: ${hash:0:20}..."
    
    # Obtenir la longueur
    local length=${#hash}
    print_info "Longueur: $length caractères"
    
    # Identification avec hashid
    echo -e "\n${YELLOW}Types possibles détectés par hashid:${NC}"
    hashid "$hash" | head -10
    echo
}

detect_hash_format() {
    local hash=$1
    local length=${#hash}
    
    # Détection par format spécifique
    if [[ $hash == \$2a\$* || $hash == \$2b\$* || $hash == \$2y\$* ]]; then
        echo "bcrypt"
    elif [[ $hash == \$6\$* ]]; then
        echo "sha512crypt"
    elif [[ $hash == \$5\$* ]]; then
        echo "sha256crypt"
    elif [[ $hash == \$1\$* ]]; then
        echo "md5crypt"
    elif [[ $hash == *:* ]]; then
        echo "salted"
    else
        # Détection par longueur
        case $length in
            32) echo "md5_like" ;;
            40) echo "sha1_like" ;;
            64) echo "sha256_like" ;;
            96) echo "sha384_like" ;;
            128) echo "sha512_like" ;;
            *) echo "unknown" ;;
        esac
    fi
}

get_hashcat_modes() {
    local format=$1
    
    case $format in
        "md5_like")
            echo "0 900 1000"  # MD5, MD4, NTLM
            ;;
        "sha1_like")
            echo "100 160"  # SHA-1, SHA-1+salt
            ;;
        "sha256_like")
            echo "1400"  # SHA-256
            ;;
        "sha384_like")
            echo "10800"  # SHA-384
            ;;
        "sha512_like")
            echo "1700"  # SHA-512
            ;;
        "bcrypt")
            echo "3200"  # bcrypt
            ;;
        "sha512crypt")
            echo "1800"  # SHA-512 crypt
            ;;
        "sha256crypt")
            echo "7400"  # SHA-256 crypt
            ;;
        "md5crypt")
            echo "500"  # MD5 crypt
            ;;
        "salted")
            echo "160 120 110"  # Modes avec salt
            ;;
        *)
            echo "0"  # Default MD5
            ;;
    esac
}

# ============================================================================
# FONCTIONS DE CRACKAGE
# ============================================================================

crack_with_hashcat() {
    local hash="$1"
    local mode="$2"
    local wordlist="$3"
    local timeout="${4:-300}"
    local additional_args="${5:-}"
    
    # Créer fichier temporaire avec timestamp unique
    local timestamp=$(date +%s%N)
    local hash_file="${TEMP_DIR}/hash_${timestamp}.txt"
    
    # Gérer le format avec salt
    if [[ $hash == *:* ]] && [[ $mode == "160" || $mode == "120" || $mode == "110" ]]; then
        echo "$hash" > "$hash_file"
    else
        echo "$hash" > "$hash_file"
    fi
    
    print_progress "Crackage mode $mode avec $(basename "$wordlist") (timeout: ${timeout}s)"
    
    # Exécuter hashcat avec timeout
    local result=""
    if timeout "$timeout" hashcat -m "$mode" -a 0 "$hash_file" "$wordlist" $additional_args --quiet --potfile-disable 2>/dev/null; then
        # Récupérer le résultat
        result=$(hashcat -m "$mode" "$hash_file" --show --potfile-disable 2>/dev/null || true)
        if [ ! -z "$result" ]; then
            print_success "Hash cracké avec mode $mode!"
            echo -e "${GREEN}Résultat: $result${NC}"
            
            # Sauvegarder le résultat
            local result_file="${RESULTS_DIR}/cracked_$(date +%Y%m%d_%H%M%S).txt"
            echo "Hash: $hash" > "$result_file"
            echo "Mode: $mode" >> "$result_file"
            echo "Wordlist: $(basename "$wordlist")" >> "$result_file"
            echo "Result: $result" >> "$result_file"
            echo "Timestamp: $(date)" >> "$result_file"
            
            rm -f "$hash_file"
            return 0
        fi
    fi
    
    rm -f "$hash_file"
    return 1
}

create_constraint_wordlist() {
    local constraint="$1"
    local source_wordlist="$2"
    local output_file="${TEMP_DIR}/constraint_${constraint}_$(date +%s).txt"
    
    case $constraint in
        "4char")
            awk 'length($0)==4' "$source_wordlist" > "$output_file"
            ;;
        "6char")
            awk 'length($0)==6' "$source_wordlist" > "$output_file"
            ;;
        "8char")
            awk 'length($0)==8' "$source_wordlist" > "$output_file"
            ;;
        "numeric")
            grep '^[0-9]*$' "$source_wordlist" > "$output_file"
            ;;
        "alpha")
            grep '^[a-zA-Z]*$' "$source_wordlist" > "$output_file"
            ;;
        *)
            cp "$source_wordlist" "$output_file"
            ;;
    esac
    
    echo "$output_file"
}

# ============================================================================
# STRATÉGIES DE CRACKAGE
# ============================================================================

strategy_fast_hash() {
    local hash="$1"
    local modes="$2"
    
    print_info "Stratégie: Hash rapide - Force brute progressive"
    
    # Tester avec différentes wordlists par ordre de probabilité
    local wordlists=("$COMMON_FILE" "$TOP100_FILE" "$TOP1000_FILE" "$ROCKYOU_FILE")
    local timeouts=(30 60 300 600)
    
    for mode in $modes; do
        print_info "Test du mode $mode..."
        
        for i in "${!wordlists[@]}"; do
            local wordlist="${wordlists[$i]}"
            local timeout="${timeouts[$i]}"
            
            if [ -f "$wordlist" ]; then
                if crack_with_hashcat "$hash" "$mode" "$wordlist" "$timeout"; then
                    return 0
                fi
            fi
        done
    done
    
    return 1
}

strategy_slow_hash() {
    local hash="$1"
    local mode="$2"
    
    print_info "Stratégie: Hash lent - Optimisation ciblée"
    
    # Wordlists par ordre de priorité (les plus petites d'abord)
    local strategies=(
        "common:$COMMON_FILE:60"
        "top100:$TOP100_FILE:300" 
        "top1000:$TOP1000_FILE:900"
        "4char:constraint:1800"
        "6char:constraint:3600"
    )
    
    for strategy in "${strategies[@]}"; do
        IFS=':' read -r name wordlist timeout <<< "$strategy"
        
        if [ "$wordlist" == "constraint" ]; then
            # Créer wordlist avec contrainte
            print_info "Création de wordlist avec contrainte $name..."
            wordlist=$(create_constraint_wordlist "$name" "$ROCKYOU_FILE")
            local count=$(wc -l < "$wordlist" 2>/dev/null || echo "0")
            if [ "$count" -eq 0 ]; then
                print_warning "Aucun mot trouvé pour contrainte $name"
                continue
            fi
            print_info "Wordlist $name créée: $count mots"
        fi
        
        if [ -f "$wordlist" ]; then
            print_progress "Test stratégie: $name"
            if crack_with_hashcat "$hash" "$mode" "$wordlist" "$timeout"; then
                return 0
            fi
        fi
    done
    
    return 1
}

strategy_salted_hash() {
    local hash="$1"
    local modes="$2"
    
    print_info "Stratégie: Hash avec salt - Format spécialisé"
    
    # Si le hash ne contient pas déjà le salt, demander à l'utilisateur
    if [[ $hash != *:* ]]; then
        print_warning "Hash avec salt détecté mais format incomplet"
        echo -e "${YELLOW}Format requis: hash:salt${NC}"
        echo -e "${YELLOW}Exemple: e5d8870e5bdd26602cab8dbe07a942c8669e56d6:monSalt${NC}"
        
        read -p "Entrez le salt (ou appuyez sur Entrée pour ignorer): " salt
        if [ ! -z "$salt" ]; then
            hash="$hash:$salt"
            print_info "Hash formaté: ${hash:0:50}..."
        else
            print_warning "Tentative sans salt explicite"
        fi
    fi
    
    # Test avec wordlists progressives
    local wordlists=("$COMMON_FILE" "$TOP100_FILE" "$TOP1000_FILE")
    local timeouts=(60 300 900)
    
    for mode in $modes; do
        print_info "Test du mode $mode pour hash salté..."
        
        for i in "${!wordlists[@]}"; do
            local wordlist="${wordlists[$i]}"
            local timeout="${timeouts[$i]}"
            
            if [ -f "$wordlist" ]; then
                if crack_with_hashcat "$hash" "$mode" "$wordlist" "$timeout"; then
                    return 0
                fi
            fi
        done
    done
    
    return 1
}

# ============================================================================
# FONCTION PRINCIPALE DE CRACKAGE
# ============================================================================

crack_hash_main() {
    local hash="$1"
    
    print_separator
    print_info "Début de l'analyse du hash"
    
    # Identification
    identify_hash "$hash"
    
    # Détection du format
    local format=$(detect_hash_format "$hash")
    print_info "Format détecté: $format"
    
    # Obtenir les modes hashcat appropriés
    local modes=$(get_hashcat_modes "$format")
    print_info "Modes hashcat à tester: $modes"
    
    print_separator
    print_progress "Début du crackage..."
    
    # Choisir la stratégie selon le format
    case $format in
        "bcrypt"|"sha512crypt"|"sha256crypt"|"md5crypt")
            if strategy_slow_hash "$hash" "${modes%% *}"; then
                return 0
            fi
            ;;
        "salted")
            if strategy_salted_hash "$hash" "$modes"; then
                return 0
            fi
            ;;
        *)
            if strategy_fast_hash "$hash" "$modes"; then
                return 0
            fi
            ;;
    esac
    
    return 1
}

# ============================================================================
# FONCTIONS UTILITAIRES
# ============================================================================

show_help() {
    echo -e "${CYAN}Utilisation:${NC}"
    echo "  $0 HASH_VALUE                 # Cracker un hash"
    echo "  $0 -f FILE                    # Cracker depuis un fichier"
    echo "  $0 -h, --help                # Afficher cette aide"
    echo
    echo -e "${CYAN}Exemples:${NC}"
    echo "  $0 48bb6e862e54f2a795ffc4e541caed4d"
    echo "  $0 'e5d8870e5bdd26602cab8dbe07a942c8669e56d6:salt'"
    echo "  $0 -f hash_list.txt"
    echo
    echo -e "${CYAN}Types de hash supportés:${NC}"
    echo "  • MD5, MD4, NTLM (32 caractères)"
    echo "  • SHA-1 (40 caractères)"  
    echo "  • SHA-256 (64 caractères)"
    echo "  • bcrypt (\$2a\$...)"
    echo "  • SHA-512 crypt (\$6\$...)"
    echo "  • Hash avec salt (hash:salt)"
}

cleanup() {
    print_info "Nettoyage des fichiers temporaires..."
    rm -rf "$TEMP_DIR"/*.txt 2>/dev/null || true
}

show_final_stats() {
    local start_time="$1"
    local end_time="$2"
    local success="$3"
    
    local duration=$((end_time - start_time))
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))
    
    print_separator
    echo -e "${BLUE}📊 STATISTIQUES FINALES${NC}"
    echo -e "Durée totale: ${minutes}m ${seconds}s"
    echo -e "Timestamp: $(date)"
    
    if [ "$success" == "true" ]; then
        echo -e "Statut: ${GREEN}✅ SUCCÈS${NC}"
        echo -e "Résultats sauvegardés dans: ${RESULTS_DIR}/"
    else
        echo -e "Statut: ${RED}❌ ÉCHEC${NC}"
        echo -e "\n${YELLOW}Suggestions:${NC}"
        echo "1. Rechercher le hash en ligne (CrackStation, MD5Decrypt)"
        echo "2. Essayer d'autres wordlists spécialisées"
        echo "3. Utiliser l'attaque par masque si pattern connu"
        echo "4. Vérifier le format du hash (salt, etc.)"
    fi
    print_separator
}

# ============================================================================
# FONCTION PRINCIPALE
# ============================================================================

main() {
    local start_time=$(date +%s)
    
    print_header
    
    # Gestion des arguments
    if [ $# -eq 0 ]; then
        show_help
        exit 1
    fi
    
    case "$1" in
        -h|--help)
            show_help
            exit 0
            ;;
        -f|--file)
            if [ -z "$2" ]; then
                print_error "Fichier requis avec l'option -f"
                exit 1
            fi
            if [ ! -f "$2" ]; then
                print_error "Fichier non trouvé: $2"
                exit 1
            fi
            print_info "Mode fichier non encore implémenté"
            exit 1
            ;;
        *)
            local hash="$1"
            ;;
    esac
    
    # Initialisation
    create_directories
    check_dependencies
    setup_wordlists
    
    # Validation du hash
    if [ -z "$hash" ]; then
        print_error "Hash vide fourni"
        exit 1
    fi
    
    # Nettoyage au signal d'interruption
    trap cleanup EXIT INT TERM
    
    # Crackage principal
    local success="false"
    if crack_hash_main "$hash"; then
        success="true"
        print_success "Mission accomplie! 🎉"
    else
        print_error "Hash non cracké avec les méthodes automatiques"
    fi
    
    # Statistiques finales
    local end_time=$(date +%s)
    show_final_stats "$start_time" "$end_time" "$success"
    
    # Nettoyage final
    cleanup
    
    # Code de sortie
    if [ "$success" == "true" ]; then
        exit 0
    else
        exit 1
    fi
}

# ============================================================================
# EXÉCUTION
# ============================================================================

main "$@"
