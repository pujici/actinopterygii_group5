#!/bin/bash

#blast_search.sh 

#Author: Fish Group  

#V1 October 12, 2026

#Description: 
# This is the steps for collecting fish genomic data 

# Usage: 


#Required inpute file 


#EDIT -----------
##Step 1: Define and Make Directories 
##Step 2: Create species.txt and fill with fish species names
##Step 3: Download genomic data for each species in species.txt using datasets command
##Step 4: Convert the assembly_data_report.jsonl files to a single tsv file for analysis
##Step 5: Get stats for each protein and cds file for each species and save to a summary file

##Variables for  Working Directory 
WORKDIR="genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"

##Variables for species.txt
SPECIES_LIST="${INPUTDIR}/species.txt"

##Make Directories 
mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}"

##Create species.txt and fill with fish species names
touch ${INPUTDIR}/species.txt 
printf "Danio rerio\nOryzias latipes\nTakifugu rubripes\n" > ${INPUTDIR}/species.txt

##Download genomic data for each species in species.txt using datasets command 
while read -r "SPECIES NAME" in $(${INPUTDIR}/species.txt); do
    ##Download and unzip the genomic data for each species
    datasets download genome taxon "${SPECIES NAME}" --reference --assembly-source RefSeq --include cds,protein --filename ${INPUTDIR}/"${SPECIES NAME}_genome.zip"
    unzip ${INPUTDIR}/"${SPECIES NAME}_genome.zip" -d ${INPUTDIR}/"${SPECIES NAME}_genome"

    ##Rename cds.fna and protein.faa files to include species name
    mv ${INPUTDIR}/"${SPECIES NAME}_genome"/cds.fna ${INPUTDIR}/"${SPECIES NAME}_genome"/"${SPECIES NAME}_cds.fna"
    mv ${INPUTDIR}/"${SPECIES NAME}_genome"/protein.faa ${INPUTDIR}/"${SPECIES NAME}_genome"/"${SPECIES NAME}_protein.faa"

done 

##Convert the assembly_data_report.jsonl files to a single tsv file for analysis
cat ${INPUTDIR}/*/ncbi_dataset/data/assembly_data_report.jsonl > ${OUTPUTDIR}/assembly_data_report.jsonl

dataformat tsv genome --inputfile ${INPUTDIR}/assembly_data_report.jsonl -- fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > ${OUTPUTDIR}/genomes_summary.tsv

##Get stats for each protein and cds file for each species and save to a summary file
##Check all _cds.fna files 
for f in ${INPUTDIR}/*_cds.fna; do 
    seqkit stats "$f" 
    done > ${OUTPUTDIR}/cds_statistics.txt

##Check all _protein.faa files
for f in ${INPUTDIR}/*_protein.faa; do
    seqkit stats "$f" 
    done > ${OUTPUTDIR}/protein_statistics.txt  


