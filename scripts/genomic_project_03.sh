#!/bin/bash

#genomic_project_03.sh 

#Author: Fish Group  

#V1 October 24, 2026

# Purpose:     Prepare the CDS files of 15 vertebrate species for OrthoFinder.
#              For each species it:
#                1. removes pseudogenes and partial CDS
#                2. keeps the longest isoform per gene
#                3. renames headers to short codes and saves a table linking new names to original headers
#                4. translates the clean CDS into proteins

##Variables for  Working Directory 

WORKDIR="testing_genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"
ORTHODIR="${WORKDIR}/${ANALYSISDIR}/orthofinder"

CODEFILE="species_codes.txt"

COUNTS="${ANALYSISDIR}/sequence_counts.tsv"

#ARRAY for species.txt
#SPECIES=("Homo sapiens" "Mus musculus" "Bos taurus" "Gallus gallus" "Taeniopygia guttata" "Anas platyrhynchos" "Anolis carolinensis" "Alligator mississippiensis" "Chrysemys picta" "Xenopus tropicalis" "Rana temporaria" "Bufo bufo" "Danio rerio" "Oryzias latipes" "Takifugu rubripes")

mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}" "${ORTHODIR}"
# This command should make directories if not already existing

#Updated code 10/24

# Create folders and the species codes file

if [ ! -s "$CODEFILE" ]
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

# If species_codes.txt does not exist (or is empty), create it.
# [ ! -s FILE ] is true when the file is missing or has size 0.
# cat > FILE << 'EOF' writes everything between the two EOF lines into the file.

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


#Remove pseudogenes and partial CDS 

seqkit grep -n -r -p "protein_id=" "$CDS" \
    | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" \
    > "$ANALYSISDIR/${CODE}_complete.fna"
# This command should remove pseudogenes and partial CDS by filtering with grep for the full header.

# Keep the longest CDS per gene

seqkit fx2tab -n -l "$ANALYSISDIR/${CODE}_complete.fna" \
    | awk -F'\t' '{ match($1, /\[gene=[^]]+\]/); gene = substr($1, RSTART+6, RLENGTH-7); split($1, id, " "); print gene "\t" id[1] "\t" $2 }' \
    | sort -t$'\t' -k1,1 -k3,3nr \
    | awk -F'\t' '!seen[$1]++ {print $2}' \
    > "$ANALYSISDIR/${CODE}_longest_ids.txt"
# This command should keep the longest CDS per gene by turning the FASTA into a table that is tab seperated for the computer to read and only keep the wanted information. Then it saves the list with one ID per gene (the longest).

seqkit grep -f "$ANALYSISDIR/${CODE}_longest_ids.txt" \
    "$ANALYSISDIR/${CODE}_complete.fna" \
    > "$ANALYSISDIR/${CODE}_longest.fna"
# This command should keep the longest CDS per gene on the FASTA table, and puts out only one sequence per gene.


# Rename headers and save a lookup table 

seqkit fx2tab -n "$ANALYSISDIR/${CODE}_longest.fna" \
    > "$ANALYSISDIR/${CODE}_original_headers.tmp"
# This command should create a lookup table of original headers into a temp file.

seqkit replace -n -p '.+' -r "${CODE}_{nr}" --nr-width 5 \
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


# Translate the clean CDS into proteins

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

seqkit stats -a "$ANALYSISDIR"/*_longest.fna
# This command runs seqkit stats on all the longest CDS files

seqkit stats -a "$ORTHODIR"/*_protein.faa
# This command runs seqkit stats on all the protein files

echo "Done."
echo "  Final proteins for OrthoFinder: $ORTHODIR"
echo "  Header lookup tables:           $ANALYSISDIR/*_headers_index.txt"
echo "  Sequence counts per step:       $COUNTS"
# This command prints a completion message when the script is finished







#Work done in class 10/21

# Create table for new headers from species list
#printf "%-20s %s\n" "Homo_sapiens" "homSap" > ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Mus_musculus" "musMus" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Bos_taurus" "bosTau" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Gallus_gallus" "galGal" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Taeniopygia_guttata" "taeGut" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Anas_platyrhynchos" "anaPla" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Anolis_carolinensis" "anoCar" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Alligator_mississippiensis" "allMis" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Chrysemys_picta" "chrPic" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Xenopus_tropicalis" "xenTro" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Rana_temporaria" "ranTem" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Bufo_bufo" "bufBufo" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Danio_rerio" "danRer" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Oryzias_latipes" "oryLat" >> ${INPUTDIR}/new_headers.txt
#printf "%-20s %s\n" "Takifugu_rubripes" "takRub" >> ${INPUTDIR}/new_headers.txt
# Set up species code via filtering and renaming

#while read -r SPECIES LABEL; do
    #seqkit grep -n -r -p "protein_id=" ${INPUTDIR}/${SPECIES}_cds.fna | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > ${ANALYSISDIR}/${LABEL}_complete.fna
#done < ${INPUTDIR}/new_headers.txt
# This command should remove pseudogenes and partial CDS 
