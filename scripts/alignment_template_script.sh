### Alignment and Selection analysis
### Author: Diana Moreno
## Version 1
###
## Instructions:
## Modify this script with the corresponding variables


### Variables
PAL2NAL=#Write the COMPLETE path to the directory where you downloaded PAL2NAL (step 3a - genome_project_05.md)
ORTHODIR=#Write the COMPLETE path to ../Orthofinder/Results_Oct25/Single_Copy_Orthologue_Sequences
CDS_DIR=#Write the COMPLETE path to the directory where you saved the nucleotides files that you created in step 2a from genome_project_05.md
SELECTION_DIR=#Write the COMPLETE path to where you want to run the selection analysis


## Create a log file with all the Orthogroups names to assign a PREFIX

ls ${ORTHODIR} | sed 's/\.fa$//' > ${SELECTION_DIR}/OG_prefix.txt

# Remove stop codons and make alignments

while read -r PREFIX
do
    # 1. Remove the stop codon at the end of the PROTEIN sequences
    seqkit replace -s -p '\*$' -r '' ${ORTHODIR}/${PREFIX}.fa > ${SELECTION_DIR}/${PREFIX}_protein_final.faa

    # 2. Remove the stop codon at the end of the CDS sequences
    seqkit replace -s -p '(?i)(TAA|TAG|TGA)$' -r '' ${CDS_DIR}/${PREFIX}_*.fasta > ${SELECTION_DIR}/${PREFIX}_cds_final.fasta

    # 3. Protein alignment
    mafft --auto --quiet ${SELECTION_DIR}/${PREFIX}_protein_final.faa > ${SELECTION_DIR}/${PREFIX}_protein.aln

    # 4. Codon alignment
    ${PAL2NAL} ${SELECTION_DIR}/${PREFIX}_protein.aln ${SELECTION_DIR}/${PREFIX}_cds_final.fasta -output fasta > ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta

    # 5. Remove the numbers from the headers: homSap_125 -> homSap
    seqkit replace -p '_[0-9]+$' -r '' ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta > ${SELECTION_DIR}/${PREFIX}_final_aln.fasta

done < ${SELECTION_DIR}/OG_prefix.txt