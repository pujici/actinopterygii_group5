#!/bin/bash

#blast_search.sh 

#Author: Actinopterygii Group

#V1 October 12, 2026

#Description: 
# This is the steps for collecting actinopterygii genomic data 

# Usage: this script will download genomic data for a list of species, convert the assembly data report to a tsv file, and get statistics for each protein and cds file.


#Required inpute file 


#EDIT -----------
##Step 1: Define and Make Directories 
##Step 2: Create species.txt and fill with actinopterygii species names
##Step 3: Download genomic data for each species in species.txt using datasets command
##Step 4: Convert the assembly_data_report.jsonl files to a single tsv file for analysis
##Step 5: Get stats for each protein and cds file for each species and save to a summary file

# ----------------------------------------------------------------------

##Variables for  Working Directory 
WORKDIR="testing_genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"

# Creating array for the species.txt file using `LIST` variable
#LIST=("Homo sapiens" "Mus musculus" "Bos taurus" "Gallus gallus" "Taeniopygia guttata" "Anas platyrhynchos" "Anolis carolinensis" "Alligator mississippiensis" "Chrysemys picta" "Xenopus tropicalis" "Rana temporaria" "Bufo bufo" "Danio rerio" "Oryzias latipes" "Takifugu rubripes")
# An array a collection of values stored together under one variable.
# `""` are included because it tells Bash that each scientific name is one element

# ----------------------------------------------------------------------
# Step 1: Define and Make Directories
##Make Directories 
mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}"

# ----------------------------------------------------------------------
# Step 2: Create species.txt and fill with actinopterygii species names

touch ${INPUTDIR}/species.txt 

printf "Homo sapiens\nMus musculus\nBos taurus\nGallus gallus\nTaeniopygia guttata\nAnas platyrhynchos\nAnolis carolinensis\nAlligator mississippiensis\nChrysemys picta\nXenopus tropicalis\nRana temporaria\nBufo bufo\nDanio rerio\nOryzias latipes\nTakifugu rubripes\n" > ${INPUTDIR}/species.txt
#for SPECIES in ${LIST[@]}; do 
#    echo "${SPECIES}"
#done >> ${INPUTDIR}/species.txt

# ----------------------------------------------------------------------
# Step 3: Download genomic data for each species in species.txt using datasets command
while read -r SPECIES; do
    #Make the two word name into a one word variable using `tr` which tells it to replace 'space' with '_'
    OUTPUTNAME=$(echo ${SPECIES} | tr ' ' '_')

    #Download and unzip the genomic data for each species using `datasets` command
    datasets download genome taxon "${SPECIES}" --reference --assembly-source RefSeq --include cds,protein --filename ${INPUTDIR}/${OUTPUTNAME}.zip
    unzip ${INPUTDIR}/${OUTPUTNAME}.zip -d ${INPUTDIR}/${OUTPUTNAME}

    #move and rename cds.fna files 
    mv ${INPUTDIR}/${OUTPUTNAME}/ncbi_dataset/data/GCF_*/cds_from_genomic.fna ${INPUTDIR}/${OUTPUTNAME}_cds.fna
    #move and rename protein.faa files
    mv ${INPUTDIR}/${OUTPUTNAME}/ncbi_dataset/data/GCF_*/protein.faa ${INPUTDIR}/${OUTPUTNAME}_protein.faa

done < ${INPUTDIR}/species.txt

# ----------------------------------------------------------------------
# Step 4: Convert the assembly_data_report.jsonl files to a single tsv file for analysis
cat ${INPUTDIR}/*/ncbi_dataset/data/assembly_data_report.jsonl > ${OUTPUTDIR}/assembly_data_report.jsonl

dataformat tsv genome --inputfile ${OUTPUTDIR}/assembly_data_report.jsonl --fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > ${OUTPUTDIR}/genomes_summary.tsv

# ----------------------------------------------------------------------
# Step 5: Get stats for each protein and cds file for each species and save to a summary file
##Check all _cds.fna files 
for f in ${INPUTDIR}/*_cds.fna; do 
    seqkit stats $f 
    done > ${OUTPUTDIR}/cds_statistics.txt

##Check all _protein.faa files
for f in ${INPUTDIR}/*_protein.faa; do
    seqkit stats $f 
    done > ${OUTPUTDIR}/protein_statistics.txt  


