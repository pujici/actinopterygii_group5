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
# - For each species, read *_header_index.txt
#       Contains species names and gene ID and OG number
#       Pick human as reference
# - Match species code to species name
#       Make a loop grep column 1 (species name) and column 3 (gene name)
#       Create a new file with the gene name and species code
# - Match gene ID variable to orthogroup from the ortho
# 2. Remove stop codon from nucleotide and protein sequence using SeqKit
# 3. Download PAL2NAL to create codon alignments from protein and nucleotide alignments
# 4. Run MAFFT and PAL2NAL 

##Variables for  Working Directory 

WORKDIR="testing_genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"
ORTHODIR="${ANALYSISDIR}/orthofinder"
SELECTIONDIR="${ANALYSISDIR}/selection_analysis"

CODEFILE="species_codes.txt"

COUNTS="${ANALYSISDIR}/sequence_counts.tsv"

#ARRAY for species.txt
#SPECIES=("Homo sapiens" "Mus musculus" "Bos taurus" "Gallus gallus" "Taeniopygia guttata" "Anas platyrhynchos" "Anolis carolinensis" "Alligator mississippiensis" "Chrysemys picta" "Xenopus tropicalis" "Rana temporaria" "Bufo bufo" "Danio rerio" "Oryzias latipes" "Takifugu rubripes")

mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}" "${ORTHODIR}" "${SELECTIONDIR}"
# This command should make directories if not already existing

# Create a loop to grep homo sapeins from all ortho groups -> create table 

