#!/bin/bash

#selection_table.sh

#Author: Fish Group

#V1 November 23, 2026

# Purpose: The goal is to make a t

# The result:
        # Collects every p-value into one table (busted_all_genes_actinopterygii.tsv) with three columns: orthogroup, gene, p-value.
        # Filters for p < 0.05 (busted_selected_actinopterygii.tsv). These are the genes with evidence of episodic positive selection in the actinopterygii group, which is the main question of the project.
        # Takes the top 20 by lowest p-value (busted_top20_actinopterygii.tsv). This is the table that goes in your markdown report, as she asked.



##Variables for Working Directory

WORKDIR="testing_genomics_project"
ANALYSISDIR="${WORKDIR}/analysis"
SELECTIONDIR="${ANALYSISDIR}/selection_analysis"

# Group used in selection_analysis.sh
GROUP="actinopterygii"

# Table with all the SINGLE COPY genes in this structure: OG | human header | gene name
PATH_GENE_TABLE="${ANALYSISDIR}"
GENE_TABLE="new_og_gene_table.txt"

#1. Create the headers of for the final table

 printf "orthogroup\tgene\tbusted_p" > ${SELECTIONDIR}/busted_all_genes_${GROUP}.tsv

# Loop over each single copy orthogroup
while read -r OGVARIABLE REST
do
    # Get the gene name (column 3 of the gene table)
    GENE=$(grep -w "^${OGVARIABLE}" ${PATH_GENE_TABLE}/${GENE_TABLE} | awk '{print $3}')

    # Get the p-value for each gene, from the BUSTED output
    P=$(jq -r '."test results"."p-value"' ${SELECTIONDIR}/${OGVARIABLE}_${GENE}_busted.json)

    printf "${OGVARIABLE}\t${GENE}\t${P}\n" >> ${SELECTIONDIR}/busted_all_genes_${GROUP}.tsv

done < ${PATH_GENE_TABLE}/${GENE_TABLE}


#For the markdown report: after the loop, filter the genes with evidence of positive selection (p < 0.05)

awk -F'\t' 'NR==1 || $3 < 0.05' ${SELECTIONDIR}/busted_all_genes_${GROUP}.tsv > ${SELECTIONDIR}/busted_selected_${GROUP}.tsv

# Then, if there are more than 20 genes under positive selection, keep only the first 20 with the lowest p-value (header + 20 genes)

head -n 1 ${SELECTIONDIR}/busted_selected_${GROUP}.tsv > ${SELECTIONDIR}/busted_top20_${GROUP}.tsv
tail -n +2 ${SELECTIONDIR}/busted_selected_${GROUP}.tsv | sort -t$'\t' -k3,3g | head -n 20 >> ${SELECTIONDIR}/busted_top20_${GROUP}.tsv