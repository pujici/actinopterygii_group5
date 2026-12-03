#!/bin/bash

#genomic_project_03.sh 

#Author: Actinopterygii Group

#V1 October 24, 2026
# ----------------------------------------------------------------------
# Purpose: To prepare our data, we need the longest isoform, i.e. one sequence per gene, with short and identical headers in the CDS and protein files
# Clean and rename our sequences headers using `seqkit` and `awk` commands, and then get stats for each file using `seqkit`, and create a document where we can keep track of the origianl header names
# ----------------------------------------------------------------------
# Description [steps at a glance]:
# 1. Remove pseudogenes and partial CDS
# 2. Keep longest isoform
# 3. Rename sequence headers
# 4. Translate filtered CDS nucleotide sequences to protein sequences
# ----------------------------------------------------------------------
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

mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}" "${ORTHODIR}"
# This command should make directories if not already existing


# Create folders and the species codes file
if [ ! -s "$CODEFILE" ]
# `[ ! -s "$CODEFILE" ]` is true when the file is missing or has size 0. The `!` means NOT while `-s` means size greater than 0. So this is saying if the file does not exist or is empty, then create it.
then
cat > "$CODEFILE" << 'EOF'
Homo_sapiens homSap
Mus_musculus musMus
Bos_taurus bosTau
Gallus_gallus galGal
Taeniopygia_guttata taeGut
Anas_platyrhynchos anaPla
Anolis_carolinensis anoCar
Alligator_mississippiensis allMis
Chrysemys_picta chrPic
Xenopus_tropicalis xenTro
Rana_temporaria ranTem
Bufo_bufo bufBuf
Danio_rerio danRer
Oryzias_latipes oryLat
Takifugu_rubripes takRub
EOF
fi
# `cat` means to read and output the text while `>` means to redirect it into a file. The `<< 'EOF` means to read multiple lines of input until it encounters the specified `EOF` marker.
# If species_code.txt does not exist or is empty, create it.
# `[ ! -s "$CODEFILE" ]` is true when the file is missing or has size 0
# ` cat > "$CODEFILE" << 'EOF'`writes everything between the two EOF lines into the file

printf "species\tcode\toriginal\tcomplete\tlongest\tfinal_protein\n" > "$COUNTS"
# printf writes the header row of the counts table. 

while read -r NAME CODE <&3
do
    if [ -n "$ONLY" ] && [ "$CODE" != "$ONLY" ]
    then
        continue
    fi
# Reads species_codes.txt line by line: first word -> NAME, second word -> CODE.
# <&3 tells read to take its input from file descriptor 3 (opened at "done 3<").

 echo "=== Processing $NAME ($CODE) ==="
# Prints progress so you know which species is running.

# ----------------------------------------------------------------------
# Step 1: Remove pseudogenes and partial CDS 

seqkit grep -n -r -p "protein_id=" ${INPUTDIR}/${NAME}_cds.fna | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > "$ANALYSISDIR/${CODE}_complete.fna"
# This command should remove pseudogenes and partial CDS by filtering with grep for the full header.

# ----------------------------------------------------------------------
# Step 2: Keep the longest CDS per gene

seqkit fx2tab -n -l "$ANALYSISDIR/${CODE}_complete.fna" \
    | awk -F $'\t' '{ match($1, /\[gene=[^]]+\]/); gene = substr($1, RSTART+6, RLENGTH-7); split($1, id, " "); print gene "\t" id[1] "\t" $2 }' \
    | sort -t $'\t' -k1,1 -k3,3nr \
    | awk -F $'\t' '!seen[$1]++ {print $2}' \
    > "$ANALYSISDIR/${CODE}_longest_ids.txt"
# This command should keep the longest CDS per gene by turning the FASTA into a table that is tab seperated for the computer to read and only keep the wanted information. Then it saves the list with one ID per gene (the longest).

seqkit grep -f "$ANALYSISDIR/${CODE}_longest_ids.txt" \
    "$ANALYSISDIR/${CODE}_complete.fna" \
    > "$ANALYSISDIR/${CODE}_longest.fna"
# This command should keep the longest CDS per gene on the FASTA table, and puts out only one sequence per gene.

# ----------------------------------------------------------------------
# Step 3: Rename headers and save a lookup table

seqkit fx2tab -n "$ANALYSISDIR/${CODE}_longest.fna" \
    > "$ANALYSISDIR/${CODE}_original_headers.tmp"
# This command should create a lookup table of original headers into a temp file.

seqkit replace -p '.+' -r "${CODE}_{nr}" --nr-width 5 \
    "$ANALYSISDIR/${CODE}_longest.fna" \
    > "$ANALYSISDIR/${CODE}_renamed_cds.fna"
# This command should rename the headers and save a lookup table for the renamed files.

seqkit seq -n "$ANALYSISDIR/${CODE}_renamed_cds.fna" \
    > "$ANALYSISDIR/${CODE}_new_ids.tmp"
# This command should create a list of the new IDs in a temp file.

paste "$ANALYSISDIR/${CODE}_new_ids.tmp" "$ANALYSISDIR/${CODE}_original_headers.tmp" \
    > "$ANALYSISDIR/${CODE}_headers_index.txt"
# This command will paste the two files side by side seperated by a tab to create a lookup table withg names linked to genes.

rm "$ANALYSISDIR/${CODE}_new_ids.tmp" "$ANALYSISDIR/${CODE}_original_headers.tmp"
# Removes the temperary files.

# ----------------------------------------------------------------------
# Step 4: Translate the clean CDS into proteins

seqkit translate --trim "$ANALYSISDIR/${CODE}_renamed_cds.fna" \
    > "$ORTHODIR/${CODE}_protein.faa"
# This command should translate the clean CDS into proteins by converting nucleotides to amino acids


# Count sequences at each step

N_ORIG=$(grep -c ">" "$CDS")
N_COMPLETE=$(grep -c ">" "$ANALYSISDIR/${CODE}_complete.fna")
N_LONGEST=$(grep -c ">" "$ANALYSISDIR/${CODE}_longest.fna")
N_FINAL=$(grep -c ">" "$ORTHODIR/${CODE}_protein.faa")
# These define new variables to more easily make an output table and count aa sequences

printf "%s\t%s\t%s\t%s\t%s\t%s\n" "$NAME" "$CODE" "$N_ORIG" "$N_COMPLETE" "$N_LONGEST" "$N_FINAL" >> "$COUNTS"
# This command will print the counts of each gene in a table

done 3< "$CODEFILE"
# This closes the loop opened above in the "while read" loop


# Statistics on all final files

seqkit stats -a "$ANALYSISDIR"/*_longest.fna > "$ANALYSISDIR/stats_longest.txt"
# This command runs seqkit stats on all the longest CDS files

seqkit stats -a "$ORTHODIR"/*_protein.faa > "$ORTHODIR/stats_protein.txt"
# This command runs seqkit stats on all the protein files

echo "Done."
echo "  Final proteins for OrthoFinder: $ORTHODIR"
echo "  Header lookup tables:           $ANALYSISDIR/*_headers_index.txt"
echo "  Sequence counts per step:       $COUNTS"
# This command prints a completion message when the script is finished

#Testing to see if git is working?