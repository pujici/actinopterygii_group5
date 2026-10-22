#!/bin/bash

#genomic_project_03.sh 

#Author: Fish Group  

#V1 October 21, 2026

#Description: 
# This script will prepare our data by updating headers, filtering out isoforms, and creating an index to track old headers to new headers.

#Required inpute file 

##Variables for  Working Directory 
WORKDIR="testing_genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"

#ARRAY for species.txt
#SPECIES=("Homo sapiens" "Mus musculus" "Bos taurus" "Gallus gallus" "Taeniopygia guttata" "Anas platyrhynchos" "Anolis carolinensis" "Alligator mississippiensis" "Chrysemys picta" "Xenopus tropicalis" "Rana temporaria" "Bufo bufo" "Danio rerio" "Oryzias latipes" "Takifugu rubripes")

mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}"
#This command will make Directories 

# Create table for new headers from species list

printf "%-20s %s\n" "Homo_sapiens" "homSap" > ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Mus_musculus" "musMus" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Bos_taurus" "bosTau" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Gallus_gallus" "galGal" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Taeniopygia_guttata" "taeGut" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Anas_platyrhynchos" "anaPla" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Anolis_carolinensis" "anoCar" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Alligator_mississippiensis" "allMis" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Chrysemys_picta" "chrPic" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Xenopus_tropicalis" "xenTro" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Rana_temporaria" "ranTem" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Bufo_bufo" "bufBufo" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Danio_rerio" "danRer" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Oryzias_latipes" "oryLat" >> ${INPUTDIR}/new_headers.txt
printf "%-20s %s\n" "Takifugu_rubripes" "takRub" >> ${INPUTDIR}/new_headers.txt
# Set up species code via filtering and renaming

while read -r SPECIES LABEL; do
    seqkit grep -n -r -p "protein_id=" ${INPUTDIR}/${SPECIES}_cds.fna | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > ${ANALYSISDIR}/${LABEL}_complete.fna
done < ${INPUTDIR}/new_headers.txt
# This command should remove pseudogenes and partial CDS 
