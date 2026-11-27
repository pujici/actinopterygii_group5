#!/bin/bash

#genomic_project_05b.sh

#Actinopterygii Group

# V1 November 23, 2026
# ------------------------------------------------------------------
# Purpose:     Identify which genes evolved under positive selection for fish species.
# ------------------------------------------------------------------
# Steps:
    # 1. Read all the BUSTED JSON files and make ONE table (orthogroup, gene, p-value)
    # 2. Keep only genes with evidence of positive selection (p < 0.05)
    # 3. Make a top 20 table (lowest p-values) for the markdown report
# ------------------------------------------------------------------

#(selection_analysis.sh)

##Variables for Working Directory

WORKDIR="testing_genomics_project"
ANALYSISDIR="${WORKDIR}/analysis"
SELECTIONDIR="${ANALYSISDIR}/selection_analysis"
SPLITDIR="${SELECTIONDIR}/split"

# Same group used in selection_analysis.sh
GROUP="actinopterygii"

# Tree with {Foreground} labels (same names as the alignment!)
TREE="${GROUP}_tree.nwk"

# Table with all the SINGLE COPY genes: OG | human header | gene name
GENE_TABLE="${SPLITDIR}/YOUR_NAME_IN_LOWERCASE/xa*_list"

# Loop over each single copy orthogroup
while read -r OG
do
# Input 1: codon alignment, Output: results in JSON format
    ALIGNMENT="${SPLITDIR}/YOUR_NAME_IN_LOWERCASE/${OG}_final_aln.fasta"
    OUTPUT="${SELECTIONDIR}/${OG}_busted.json"

# Run BUSTED, only the branches labeled {Foreground} are tested
    hyphy CPU=2 busted \
        --alignment ${ALIGNMENT} \
        --tree ${TREE} \
        --branches Foreground \
        --output ${OUTPUT} \

done < ${GENE_TABLE}

# Summary: of script: the script reads the gene table, and for each gene it builds the filenames and runs BUSTED.
# Result: When it finishes, you have one _busted.json file per gene. The second script (selection_table.sh) later reads those JSON files to get the p-values.

