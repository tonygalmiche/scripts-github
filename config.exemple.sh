# Configuration de clone-module.sh et clone-pr.sh (lue par les deux scripts).
# À copier en config.sh (non versionné) et adapter.

# Dossier contenant les clones des dépôts Github (un clone par dépôt et par branche ou PR)
DEPOTS_DIR="/opt/addons/OCA"

# Dossier d'addons d'Odoo (dans l'addons_path) : y sont créés les liens vers les modules des clones
ADDONS_DIR="/opt/addons/facturation-electronique"

# Plusieurs versions d'Odoo sur le même poste : VERSION (ex. 18.0) est exportée par
# installation-modules-facturation-electronique.sh, par exemple :
# DEPOTS_DIR="/home/<user>/dev_odoo/${VERSION:-18.0}/OCA"
# ADDONS_DIR="/home/<user>/dev_odoo/${VERSION:-18.0}/facturation-electronique"
