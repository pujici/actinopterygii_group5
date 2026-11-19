#!/bin/bash

#06_prepare_files.sh 

#Author: Fish Group  

#V1 November 9, 2026

# Purpose:
#   Create an alignment of nucleotides for each Orthogroup
#   Create a meaningful filename for each nucleotide alignment
#   Make 

# workflow
# 1. Copy and rename the nucleotide and protein filename with a gene ID (each orthogroup has a gene with sequence, single-copy should have one copy per species)
# - For each species, read homsap_header_index.txt for column 1 and 3
#       Pick human as reference (input data)
#       Read .fa files from Single_Copy_orthogroups, if homosap is present, fill in Orthogroup column
#       Match species code to species name in a table
# 2. Remove stop codon from nucleotide and protein sequence using SeqKit
# 3. Download PAL2NAL to create codon alignments from protein and nucleotide alignments
# 4. Run MAFFT and PAL2NAL to make alignments for each orthogroup

##Variables for  Working Directory 

WORKDIR="testing_genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"
ORTHODIR="${ANALYSISDIR}/orthofinder"
SELECTIONDIR="${ANALYSISDIR}/selection_analysis"
PAL2NAL="btec_640/PAL2NAL"
ORTHOCOMPLETE=${ORTHODIR}/OrthoFinder/Results_Oct29


# CODEFILE="species_codes.txt"

# COUNTS="${ANALYSISDIR}/sequence_counts.tsv"

#ARRAY for species.txt
#SPECIES=("Homo sapiens" "Mus musculus" "Bos taurus" "Gallus gallus" "Taeniopygia guttata" "Anas platyrhynchos" "Anolis carolinensis" "Alligator mississippiensis" "Chrysemys picta" "Xenopus tropicalis" "Rana temporaria" "Bufo bufo" "Danio rerio" "Oryzias latipes" "Takifugu rubripes")

# mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}" "${ORTHODIR}" "${SELECTIONDIR}"
# This command should make directories if not already existing

# Create a loop to grep homo sapeins from all ortho groups -> create table 

#HomSap | Gene ID | OG
# A two column table with homsap header and the gene name

#for FILE in ${ORTHODIR}/OrthoFinder/Results_Oct29/Single_Copy_Orthologue_Sequences/*.fa; do
# 1. Get orthogroup name from the file name using basename
 #   OG=$(basename ${FILE} | sed 's/.fa//g')

# 2. Get the human header inside each orthogroup
 #   HUMAN_ID=$(seqkit seq -n -i ${FILE} | grep 'homSap')

# 3. The gene name from the headers inde; [gene=SOD1] -> SOD1]
 #   GENE=$(grep -w "${HUMAN_ID}" ${ANALYSISDIR}/homSap_headers_index.txt | grep -o 'gene=[^]]*' | sed 's/gene=//g')

 #   printf "${OG}\t${HUMAN_ID}\t${GENE}\n"

#done > ${ANALYSISDIR}new_og_gene_table.txt

# Get headers from proteins Orthogroup:

#Create file names for OG_GENE.fna 
#while read -r OG HEADER GENE; 
#do 
#Create OG_HEADER.txt to read a OG header 
#seqkit seq -n -i ${ORTHODIR}/OrthoFinder/Results_Oct29/Single_Copy_Orthologue_Sequences/${OG}.fa > ${ANALYSISDIR}/${OG}_HEADER.txt
#Rename OG.fna as OG_GENE.fna and save to selection_analysis directory
#seqkit grep -f ${ANALYSISDIR}/${OG}_HEADER.txt ${ANALYSISDIR}/*_cds.fna >> ${ANALYSISDIR}/${OG}_${GENE}.fna

#done < ${ANALYSISDIR}/new_og_gene_table.txt

## Create a log file with all the Orthogroups names to assign a PREFIX

ls ${ORTHOCOMPLETE}/Single_Copy_Orthologue_Sequences/* | sed 's/\.fa//' > OG_prefix.txt

cp OG_prefix.txt ${SELECTIONDIR}/

# Remove stop codons and make alignments

while read -r PREFIX
do
# 1. Remove the stop codon at the end of the PROTEIN sequences
    seqkit replace -s -p '\*$' -r '' ${ORTHOCOMPLETE}/Single_Copy_Orthologue_Sequences/${PREFIX}.fa > ${SELECTION_DIR}/${PREFIX}_protein_final.faa

# 2. Remove the stop codon at the end of the CDS sequences
    seqkit replace -s -p '(?i)(TAA|TAG|TGA)$' -r '' ${ANALYSISDIR}/${PREFIX}_*.fasta > ${SELECTION_DIR}/${PREFIX}_cds_final.fasta

# 3. Protein alignment
    mafft --auto --quiet ${SELECTION_DIR}/${PREFIX}_protein_final.faa > ${SELECTION_DIR}/${PREFIX}_protein.aln

# 4. Codon alignment
    ${PAL2NAL} ${SELECTION_DIR}/${PREFIX}_protein.aln ${SELECTION_DIR}/${PREFIX}_cds_final.fasta -output fasta > ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta

# 5. Remove the numbers from the headers: homSap_125 -> homSap
    seqkit replace -p '_[0-9]+$' -r '' ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta > ${SELECTION_DIR}/${PREFIX}_final_aln.fasta

done < ${SELECTION_DIR}/OG_prefix.txt



#sed 's/lcl.*.[gene=//g;s/].*//g' ${ANALYSISDIR}/homSap_headers_index.txt > ${ANALYSISDIR}/homSap_gene_ids.txt
#grep homSap ${ORTHODIR}/OrthoFinder/Results_Oct29/Single_Copy_Orthologue_Sequences/OG* > ${ANALYSISDIR}/homSap_Og.txt
    
#while read -r HOMSAP GENE
#do

    #grep $HOMSAP ${ANALYSISDIR}/homSap_Og.txt && echo $GENE

#done > ${ANALYSISDIR}/homSap_gene_ids.txt
