# scripts-github

Scripts pour installer facilement des modules Odoo publiés sur Github (OCA ou autre),
sur un serveur client comme sur un poste de développement (test d'un module ou d'une PR).

Un seul clone par dépôt et par branche (ou par PR) ; relancer un script le met à jour
(refusé s'il contient des modifications locales).

## Installation

```bash
cp config.exemple.sh config.sh    # puis adapter DEPOTS_DIR et ADDONS_DIR
ln -s "$PWD/clone-module.sh" ~/.local/bin/clone-module
ln -s "$PWD/clone-pr.sh" ~/.local/bin/clone-pr
```

Sur un serveur, les liens peuvent aussi être créés dans `/usr/local/bin`.

- `DEPOTS_DIR` : dossier des clones ;
- `ADDONS_DIR` : dossier d'addons d'Odoo (à mettre dans l'`addons_path`),
  où sont créés les liens (relatifs) vers les modules des clones.

Les deux dossiers doivent exister : les scripts ne les créent pas (`mkdir -p` avant le premier lancement).

## clone-module.sh

Clone un dépôt à une branche donnée et crée un lien vers le module demandé.

```bash
clone-module https://github.com/OCA/edi/tree/18.0/base_facturx
```

Résultat : le clone `DEPOTS_DIR/edi-18.0/` et le lien `ADDONS_DIR/base_facturx -> DEPOTS_DIR/edi-18.0/base_facturx`.

## clone-pr.sh

Clone une pull request et crée un lien vers chaque module qu'elle modifie.

```bash
clone-pr https://github.com/OCA/reporting-engine/pull/1203
```

Résultat : le clone `DEPOTS_DIR/reporting-engine-pr1203/` (branche `pr-1203`) et un lien dans `ADDONS_DIR` par module modifié.

Utilise l'API Github : définir `GITHUB_TOKEN` évite la limite de l'API non authentifiée.

## installation-modules-fromtome-oca.sh

Récupère avec `clone-module.sh` les 18 modules OCA de Fromtome (ordres de paiement LCR / SEPA,
DEB, SIRET), à la branche demandée : `19.0` pour analyser leur portage, `20.0` quand ils y seront.

```bash
./installation-modules-fromtome-oca.sh <branche:19.0|20.0>
```

## installation-modules-facturation-electronique.sh

Récupère avec `clone-module.sh` les modules OCA/Akretion de la facturation électronique,
selon la version d'Odoo et le cas d'installation :

```bash
./installation-modules-facturation-electronique.sh <version:16|18> <cas:1|2|3>
```

- version `16` ou `18` (branches `16.0` / `18.0`) ; `20` : non disponible pour le moment ;
- `1` : génération Factur-X/EN16931, sans envoi sur la PA ;
- `2` : cas 1 + envoi de la facture sur la PA ;
- `3` : cas 2 + réception des factures fournisseurs depuis la PA.

Modules propres à la version (cas 1) : `account_payment_mode` et `account_payment_partner` en 16.0 ;
`l10n_fr_siret_account` et `account_payment_method_base` en 18.0.

Tous les modules sont pris sur les branches officielles (OCA et `akretion/fr-einvoicing`), plus aucun
fork de PR depuis le 03/12/2026.

Le script exporte `VERSION` (ex. `18.0`) : `config.sh` peut s'en servir pour avoir des dossiers par
version sur un même poste (voir `config.exemple.sh`).

> Les modules `l10n_fr_einvoicing_import` et `l10n_fr_account_invoice_import` (cas 3) sont en
> `auto_install` : ils s'installent avec la dernière de leurs dépendances, mais pas lors
> de la mise à jour de la liste des applications.
