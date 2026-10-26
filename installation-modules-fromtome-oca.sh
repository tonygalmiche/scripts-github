#!/usr/bin/env bash
#
# installation-modules-fromtome-oca.sh - Récupère avec clone-module.sh les modules OCA
# nécessaires à Fromtome (ordres de paiement LCR / SEPA, DEB, SIRET), à la branche
# demandée : 19.0 pour analyser leur portage, 20.0 quand ils y seront.
#
# Les clones et les liens sont créés dans les dossiers définis dans config.sh.
#
# Usage :
#   installation-modules-fromtome-oca.sh <branche:19.0|20.0>
#
set -euo pipefail

usage() {
    echo "Usage : $0 <branche:19.0|20.0>"
    exit 1
}

BRANCHE="${1:-}"
case "$BRANCHE" in
    19.0|20.0) ;;
    *) usage ;;
esac

SCRIPT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
CLONE_MODULE="${SCRIPT_DIR}/clone-module.sh"

# Modules au format <owner>/<repo>/<module>, dans l'ordre de portage (dépendances d'abord)
MODULES=(
    OCA/reporting-engine/report_xlsx
    OCA/l10n-france/l10n_fr_state
    OCA/l10n-france/l10n_fr_siret
    OCA/intrastat-extrastat/product_harmonized_system
    OCA/intrastat-extrastat/intrastat_base
    OCA/account-payment/account_payment_method_base
    OCA/reporting-engine/report_xlsx_helper
    OCA/l10n-france/l10n_fr_department
    OCA/intrastat-extrastat/product_harmonized_system_stock
    OCA/bank-payment-alternative/account_payment_base_oca
    OCA/intrastat-extrastat/intrastat_product
    OCA/bank-payment-alternative/account_payment_base_oca_sale
    OCA/bank-payment-alternative/account_payment_batch_oca
    OCA/l10n-france/l10n_fr_intrastat_product
    OCA/bank-payment-alternative/account_payment_sepa_base
    OCA/l10n-france/account_payment_fr_lcr
    OCA/bank-payment-alternative/account_payment_sepa_credit_transfer
    OCA/l10n-france/l10n_fr_account_payment_intl_credit_transfer
)

echo "== Modules OCA de Fromtome, branche ${BRANCHE} : ${#MODULES[@]} module(s) =="

ERREURS=()
NOMS=()
for path in "${MODULES[@]}"; do
    IFS=/ read -r owner repo module <<< "$path"
    NOMS+=("$module")
    echo
    if ! "$CLONE_MODULE" "https://github.com/${owner}/${repo}/tree/${BRANCHE}/${module}"; then
        ERREURS+=("$module")
    fi
done

# Librairies Python demandées par les modules (external_dependencies de leur manifest)
source "${SCRIPT_DIR}/config.sh"
LIBS=$(python3 -I - "$ADDONS_DIR" "${NOMS[@]}" <<'EOF'
import ast, os, re, sys
addons_dir, libs = sys.argv[1], {}
for module in sys.argv[2:]:
    manifest = os.path.join(addons_dir, module, "__manifest__.py")
    if not os.path.isfile(manifest):
        continue
    with open(manifest) as f:
        python = ast.literal_eval(f.read()).get("external_dependencies", {}).get("python", [])
    for spec in python:
        nom = re.split(r"[<>=!~ ]", spec, maxsplit=1)[0]
        if len(spec) > len(libs.get(nom, "")):  # garde la version minimale si elle est précisée
            libs[nom] = spec
print(" ".join(f"'{spec}'" for spec in sorted(libs.values())))
EOF
)

echo
if [ ${#ERREURS[@]} -gt 0 ]; then
    echo "== Terminé avec ${#ERREURS[@]} erreur(s) : ${ERREURS[*]} =="
    exit 1
fi
echo "== Terminé =="
if [ -n "$LIBS" ]; then
    echo "- Installer ou mettre à jour les librairies Python dans l'environnement d'Odoo :"
    echo "  pip install --user --break-system-packages ${LIBS}"
fi
echo "- Mettre à jour la liste des applications dans Odoo, puis installer les modules"
