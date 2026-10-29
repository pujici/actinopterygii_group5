#!/bin/bash

#genomic_project_03_orthofinder.sh 

#Author: Fish Group  

#V1 October 28, 2026

# Purpose:     Find the orthologs of 15 vertebrate species using OrthoFinder.
#              For each species it:
#                1. runs an All-vs-all search of the protein sequences using DIAMOND
#                2. clusters the proteins into orthogroups using OrthoFinder
#                3. creates a gene tree based on the orthogroups
#                4. creates a species tree based on the gene trees to tell apart orthologs from paralogs and to detect duplications

# Requirements: OrthoFinder installed (and DIAMOND, which it uses). Have run 02 and 03 before this script.


##Variables for  Working Directory 

WORKDIR="testing_genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"
ORTHODIR="${ANALYSISDIR}/orthofinder"

CODEFILE="species_codes.txt"

COUNTS="${ANALYSISDIR}/sequence_counts.tsv"

#ARRAY for species.txt
#SPECIES=("Homo sapiens" "Mus musculus" "Bos taurus" "Gallus gallus" "Taeniopygia guttata" "Anas platyrhynchos" "Anolis carolinensis" "Alligator mississippiensis" "Chrysemys picta" "Xenopus tropicalis" "Rana temporaria" "Bufo bufo" "Danio rerio" "Oryzias latipes" "Takifugu rubripes")

THREADS=1
# Number of threads for the sequence searches (-t)

ANALYSIS_THREADS=2
# Number of threads for the analysis steps (-a), such as building trees.

orthofinder -f "$ORTHODIR" -t "$THREADS" -a "$ANALYSIS_THREADS"
# This command runs OrthoFinder (a program) with three flags that mean:
# -f FOLDER - input folder with one protein FASTA file per species.
# -t THREADS - threads used for the all-vs-all DIAMOND search (slowest step).
# -a THREADS - threads used for the later analysis steps.
# Results are written to a new folder: analysis/orthofinder/OrthoFinder/Results_<date>/

echo "OrthoFinder finished. Results are in $ORTHODIR/OrthoFinder"