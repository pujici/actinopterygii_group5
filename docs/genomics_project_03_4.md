# Genomics Project: Part III

#### Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

#### Date: Oct 26, 2026
#### Completed: Nov 16, 2026

#### Version control through GitHub

#### How to Run: To run this script, save it as genomics_project_03.sh and execute it in your terminal using Bash.

#### Purpose: To prepare CDS and protein sequences from 15 vertebrate species for orthology analysis using OrthoFinder.

## Project Week 3 Goals

- Markdown report per activity
- Script in `.sh` extension, at least one per activity
- GitHub repository updates
- Sequence preparation and statistics
- OrthoFinder script submitted for instructor review


#### <u>Process:</u>
1. <u>Understand Orthofinder:</u> OrthoFinder compares protein sequences from different species to identify orthologous genes and study evolutionary relationships.
2. <u>Inspect the CDS files:</u> Inspect the original CDS FASTA files to identify multiple isoforms, long headers, pseudogenes, partial CDS, and mismatched CDS and protein identifiers
3. <u>Define the Species Codes:</u> assign a short code to each species so the sequence headers are consistent.



### Step 1: Define the Species Codes

#### Goal
Assign a short code to each species so the sequence headers are consistent.

```text

mkdir -p "${INPUTDIR}" "${OUTPUTDIR}" "${ANALYSISDIR}" "${ORTHODIR}"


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

printf "species\tcode\toriginal\tcomplete\tlongest\tfinal_protein\n" > "$COUNTS"

while read -r NAME CODE <&3
do
    if [ -n "$ONLY" ] && [ "$CODE" != "$ONLY" ]
    then
        continue
    fi

 echo "=== Processing $NAME ($CODE) ==="

```
#### Table 1. Species Name and designated code name
| Species | Code |
|---|---|
| *Homo sapiens* | homSap |
| *Mus musculus* | musMus |
| *Bos taurus* | bosTau |
| *Gallus gallus* | galGal |
| *Taeniopygia guttata* | taeGut |
| *Anas platyrhynchos* | anaPla |
| *Anolis carolinensis* | anoCar |
| *Alligator mississippiensis* | allMis |
| *Chrysemys picta* | chrPic |
| *Xenopus tropicalis* | xenTro |
| *Rana temporaria* | ranTem |
| *Bufo bufo* | bufBuf |
| *Danio rerio* | danRer |
| *Oryzias latipes* | oryLat |
| *Takifugu rubripes* | takRub |

### Step 2: Remove Pseudogenes and Partial CDS

Use `seqkit grep` to keep records containing `protein_id=` and exclude pseudogenes and partial CDS.

```text
seqkit grep -n -r -p "protein_id=" ${INPUTDIR}/${NAME}_cds.fna | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > "$ANALYSISDIR/${CODE}_complete.fna"

```

### Step 3: Keep the Longest CDS per Gene

Select the longest CDS for each gene so that each gene is represented by only one sequence.

```text
seqkit fx2tab -n -l "$ANALYSISDIR/${CODE}_complete.fna" \
    | awk -F'\t' '{ match($1, /\[gene=[^]]+\]/); gene = substr($1, RSTART+6, RLENGTH-7); split($1, id, " "); print gene "\t" id[1] "\t" $2 }' \
    | sort -t$'\t' -k1,1 -k3,3nr \
    | awk -F'\t' '!seen[$1]++ {print $2}' \
    > "$ANALYSISDIR/${CODE}_longest_ids.txt"

seqkit grep -f "$ANALYSISDIR/${CODE}_longest_ids.txt" \
    "$ANALYSISDIR/${CODE}_complete.fna" \
    > "$ANALYSISDIR/${CODE}_longest.fna"

```

### Step 4: Rename the Sequences

- Rename the sequences using the species code and a five-digit number, such as `homSap_00001`. 
- Save a mapping table connecting the new identifiers to the original headers and gene or protein identifiers.

```text
seqkit fx2tab -n "$ANALYSISDIR/${CODE}_longest.fna" \
    > "$ANALYSISDIR/${CODE}_original_headers.tmp"

seqkit replace -p '.+' -r "${CODE}_{nr}" --nr-width 5 \
    "$ANALYSISDIR/${CODE}_longest.fna" \
    > "$ANALYSISDIR/${CODE}_renamed_cds.fna"

seqkit seq -n "$ANALYSISDIR/${CODE}_renamed_cds.fna" \
    > "$ANALYSISDIR/${CODE}_new_ids.tmp"

paste "$ANALYSISDIR/${CODE}_new_ids.tmp" "$ANALYSISDIR/${CODE}_original_headers.tmp" \
    > "$ANALYSISDIR/${CODE}_headers_index.txt"

rm "$ANALYSISDIR/${CODE}_new_ids.tmp" "$ANALYSISDIR/${CODE}_original_headers.tmp"

```

### Step 5: Translate CDS into Proteins

- Translate the filtered and renamed CDS sequences into protein sequences. 
- Make sure the identifiers in the CDS and protein FASTA files match.

```text

seqkit translate --trim "$ANALYSISDIR/${CODE}_renamed_cds.fna" \
    > "$ORTHODIR/${CODE}_protein.faa"

N_ORIG=$(grep -c ">" "$CDS")
N_COMPLETE=$(grep -c ">" "$ANALYSISDIR/${CODE}_complete.fna")
N_LONGEST=$(grep -c ">" "$ANALYSISDIR/${CODE}_longest.fna")
N_FINAL=$(grep -c ">" "$ORTHODIR/${CODE}_protein.faa")    

printf "%s\t%s\t%s\t%s\t%s\t%s\n" "$NAME" "$CODE" "$N_ORIG" "$N_COMPLETE" "$N_LONGEST" "$N_FINAL" >> "$COUNTS"

done 3< "$CODEFILE"

```

### Step 6: Compare Sequence Statistics

- Record the number of sequences at each stage to check that filtering and longest-isoform selection worked correctly.
- Get statistics on all final files
- Run seqkit for all the longest CDS files and protein files
- Send a completion message when script is finished

```text
seqkit stats -a "$ANALYSISDIR"/*_longest.fna > "$ANALYSISDIR/stats_longest.txt"

seqkit stats -a "$ORTHODIR"/*_protein.faa > "$ORTHODIR/stats_protein.txt"

echo "Done."
echo "  Final proteins for OrthoFinder: $ORTHODIR"
echo "  Header lookup tables:           $ANALYSISDIR/*_headers_index.txt"
echo "  Sequence counts per step:       $COUNTS"
```
#### Table 2. Statistics of sequences at each stage during filtering
| Species Name | Species Code | Complete | Longest | Final_Protein |
|---|---|---|---|---|
| Homo sapiens | homSap | 144634 | 20055 | 20055 |
| Mus musculus | musMus | 97285 | 22148 | 22148 |
| Bos taurus | bosTau | 64537 | 21460 | 21460 |
| Gallus gallus | galGal | 68446 | 17790 | 17790 |
| Taeniopygia guttata | taeGut | 47568 | 16736 | 16736 |
| Anas platyrhynchos | anaPla | 52999 | 17592 | 17592 |
| Anolis carolinensis | anoCar | 47301 | 20322 | 20322 |
| Alligator mississippiensis | allMis | 47896 | 20125 | 20125 |
| Chrysemys picta | chrPic | 84720 | 24920 | 24920 |
| Xenopus tropicalis | xenTro | 44282 | 21631 | 21631 |
| Rana temporaria | ranTem | 21631 | 23247 | 23247 |
| Bufo bufo | bufBuf | 37909 | 21317 | 37909 |
| Danio rerio | danRer | 93950 | 28401 | 28401 |
| Oryzias latipes | oryLat | 62190 | 23530 | 23530 |
| Takifugu rubripes | takRub | 46633 | 21952 | 21952 |

### Step 7: Prepare Files for OrthoFinder and Orthofinder Script

- Organize the final protein FASTA files so each species has its own file. 
- Check that the sequence headers and identifiers are consistent.
- Create a separate script named `genomic_project_03_orthofinder.sh`. Submit the script for instructor review before running OrthoFinder.
- orthofinder script runs a program with three flags: `-f FOLDER`, `-t THREADS`, and `-a THREADS`. 
- Results are found in orthofinder folder

```text
WORKDIR="testing_genomics_project"
INPUTDIR="${WORKDIR}/input_data"
OUTPUTDIR="${WORKDIR}/output_data"
ANALYSISDIR="${WORKDIR}/analysis"
ORTHODIR="${ANALYSISDIR}/orthofinder"

CODEFILE="species_codes.txt"

COUNTS="${ANALYSISDIR}/sequence_counts.tsv"

THREADS=1

ANALYSIS_THREADS=2

orthofinder -f "$ORTHODIR" -t "$THREADS" -a "$ANALYSIS_THREADS"
echo "OrthoFinder finished. Results are in $ORTHODIR/OrthoFinder"

```

### Expected OrthoFinder Outputs

```text
- Orthogroups
- Gene trees
- Species tree
- Gene duplication events
- Comparative genomics statistics
```

## Results of Orthofinder

### 1. Orthofinder Outputs

Explore the OrthoFinder results

*We gave OrthoFinder 15 protein files. How many files did it give us back?*

#### Table 3. Summary of Orthofinder results (Includes directories and files)
| Directory / file | What is inside? (your own words) | Number of files | Will we use it? For which step? |
| --- | --- | --- | --- |
| `Orthogroups/Orthogroups.tsv` | A List of ID of each protein with the Code name and number of the protein for each Ortholog Gene | 1 | No |
| `Orthogroups/Orthogroups.GeneCount.tsv` |A table of each gene and how many orthologs each species has for the gene|1 | Selection of which genes have single copies or have been lost to a class |
| `Orthogroups/Orthogroups_SingleCopyOrthologues.txt` |List of all Orthologue Genes without the protein IDs |1 |No |
| `Orthogroups/Orthogroups_UnassignedGenes.tsv` |The file includes one column titled `Orthogroup` and the following columns are the species identifier name. The entries beneath these species identifiers include the species identifier and a gene identifier. The columns appear to be quite empty with occasional entries. |1 |I think we will use this file when we a looking for gene loss and it appears that this file contains orthologs that don't necessarily match the regular orthologs |
| `Orthogroup_Sequences/` |This directory generated a long list of FASTA files (`.fa`) files that seem to represent one orthogroup. Upon opening one of the files, it has a list of the amino acid seqeuences of the each ortholog of the 15 species that we pulled from othrofinder |29743|I believe this directory displays the assigned orthogroups so I think we will use this inconjunction with the unassigned file. Although there are nearly 30k files | |
| `Single_Copy_Orthologue_Sequences/` |This directory includes a list of many fasta files (`.fa`) and within each file there is a single copy of a gene in each species. In other words, it includes one sequence per species  |5057 |I think we will be using this during our positive gene selection |
| `Gene_Trees/` |We do not have this file| | |
| `Resolved_Gene_Trees/` |This file contains the resolved gene trees for the orthogroups in a specific format. The trees show the evolutionary relationship between protein sequences. |1 |Yes, it can be used to show duplication of genes and evolutionary history of genes. |
| `Species_Tree/` |Contains the species-level evolutionary tree showing relationships among all 15 species. Includes a concatenated alignment and tree files with node labels and rooted tree information. |3 |Yes, can be used for downstream analysis to understand evolutionary relationships and compare gene trees. |
| `Orthologues/` |Protein orthologues for each species, tsv files |30 |Infer punitive gene losses|
| `Gene_Duplication_Events/` |Gene Duplication Events, a Newwick phylogenetic tree | 2 |Identifies where gene duplication events occurred as species evolved and which genes are involved|Infer punitive gene losses |
| `Comparative_Genomics_Statistics/` |Gene duplication events, orthologous relationships, and overall genomic similarities and differences across the species analyzed |9 |Infer gene punitive gene losses |
| `Phylogenetic_Hierarchical_Orthogroups/` (only in some versions) | This directory holds files that show where common ancestors have divergent genes based on nodes of the full phylogentic tree; lets you zoom into certain parts of genetic trees to better see gene duplication or gene loss | 13 | Yes |
| `WorkingDirectory/` | This directoty holds all of the intermediate files; or files that the computer is using to help it run the rest of the code and create trees and orthogroups | 270 | No |
| `Log.txt` and `Citation.txt` | This file tells the reader which file was used for the computational work it just processed; as well as tells the reader where to find Trees and Clusters; the Citation file tells you who and what to cite if you arepubliching work using this software | 0 | No |



❓<u>Answer the following questions by looking at the files (write the command you used for each one)</u>❓
> **Question 1.** What is the difference between `Orthogroups.tsv` and `Orthogroups.GeneCount.tsv`? Which one would you use to find the **gene names** of an orthogroup, and which one to find **how many copies** each species has?
> 
> ***Answer:*** `Orthogroups.tsv` lists the ID of each protein listed for each ortholog and `Orthogroups.GeneCount.tsv` is a table that counts how many copies of each ortholog are found per species. `Orthogroups.GeneCount.tsv` would be used to find how many copies each species has.
>
> *Commands used*
> ``` 
> cd [*folder where you downloaded Orthofinder results*]
> cat Orthogroups.tsv
> ```

> **Question 2.** Pick one orthogroup from `Orthogroups_SingleCopyOrthologues.txt`. How many sequences does its file in `Single_Copy_Orthologue_Sequences/` have? Why that number?
>
> ***Answer:*** Choosing the OG0006439, we identify that there are 15 sequences in this fasta. We get 15 because there is one sequence per species.
>
> *Commands used*
> ```
> cd Single_Copy_Orthologue_Sequences
> grep -c ">" OG0006439.fa
> A number will be printed on the terminal
> ```

> **Question 3.** Pick one large orthogroup (e.g. `OG0000000`). How many genes does it have? 
> 
> ***Answer:*** OG0000000 has 3158 genes.
> 
> *Commands used*
> ```
> cd Orthogroup_Sequences/
> grep -c ">" OG0000000.fa
> ```

> **Question 4.** Open `Orthologues/`. How is it organized? What would you open to find the mouse ortholog of a human gene?
>
> ***Answer:*** The `Orthologues/` directory is organized by species, with a separate subfolders for each of the 15 species. Within each folder, there are `.tsv` fules containing  pairwaise orthoglogue comparisons aginst the other species. To find the mouse ortholog of a human gene, you would navigate to the `homSap_protein_v_musMus_protein` folder and open the `homSap_protein_v_musMus_protein.tsv` file. From there you would be able to find orthologs of the mouse gene of the human gene
>

> **Question 5.** Look at the gene names inside any file. Can you tell which gene `homSap_00123` is? What file do you need to translate it back to a gene name?
>
> ***Answer:*** [Using VS code] In the `Orthologues` folder, search for the the file titled `homSap_protein.tsv` and ctrl+F to specifically look for `homSap_00123`. In the same row, there will be an indicated Orthogroup (in this case it will be OG0011529). With this orthogroup, go to the homSAP_headers_index.txt file and Ctrl+F to find the gene name (in this case it will be gene=CLSTN1)

<u>The following questions and table will require the information from these files:</u> <br>***Open `Comparative_Genomics_Statistics/Statistics_Overall.tsv` and `Statistics_PerSpecies.tsv`***


#### Table 4. Species Report
| Species | Number of genes | Number (%) of genes in Orthogroups | Number of unassigned genes | Number of genes in species-specific orthogroups |
| --- | --- | --- | --- | --- |
| `allMis` | 20125 | 98.2 | 359 | 30 |
| `anaPla` | 17592 | 98.9 | 192 | 22 |
| `anoCar` | 20322 | 97.3 | 551 | 71 |
| `bosTau` | 21460 | 96.5 | 746 | 43 |
| `bufBuf` | 21317 | 98.0 | 429 | 39 |
| `chrPic` | 24920 | 97.8 | 549 | 116 |
| `danRer` | 28401 | 94.8 | 1470 | 205 |
| `galGal` | 17790 | 95.8 | 749 | 53 |
| `homSap` | 20055 | 97.3 | 547 | 49 |
| `musMus` | 22148 | 97.5 | 557 | 105 |
| `oryLat` | 23530 | 97.9 | 495 | 103 |
| `ranTro` | 23247 | 96.5 | 820 | 120 |
| `taeGut` | 16736 | 97.5 | 424 | 26 |
| `takRub` | 21952 | 98.1 | 426 | 72 |
| `xenTro` | 21631 | 98.0 | 429 | 96 |


❓<u>Answer the following questions using the information in the table 2</u>❓
> What % of all genes was assigned to orthogroups? Is any species far below the others? Why could that happen?
>
> - ***Answer:*** Most of the species had 96-98% of their genes assigned to orthogroups with the exception of the zebrafish having a lower percentage assigned at 94.8%. The larger difference here could be owed to the species' genes having been diverged more than in the other 14 species making the harder to draw an orthologous relationship between them.

> How many orthogroups contain **all** species? How many are **single-copy** in all species?
>
> - ***Answer:*** Orthogroups containing all 15 species: 9916 ; For Single-copy orthogroups there are 5056.

> Teleost fishes had an extra whole-genome duplication. How do you think this affects the number of single-copy orthogroups across our 15 species?
>
> - ***Answer:*** It would limit the pool of true single-copy orthogroups since it doubles every gene across the genome.

> Compare the number of genes per species with the numbers from your Part III table (after keeping the longest CDS). Do they match? They must! If they don't, what went wrong?
>
> - ***Answer:*** Yes, the numbers match for all 15 species. The number of genes reported by Orthofinder is the same as the number of the longest CDS sequences from Part III.

# Genomics Project: Part IV

**NOTE:** This section has a new script file now named `genomic_project_04.sh`
#### How to Run: To run this script, save it as genomics_project_04.sh and execute it in your terminal using Bash.

### 1. Count, edit and filter the orthogroup table 

The objective here is to identify the orthogroups that are lost or have a single copy in select actinopterygii species (*Danio rerio*, *Oryzias lapites*, and *Takifugu rubripes*)



Look at the column names in: `Orthogroups.GeneCount.tsv` using `head -n 1`

<u>Output:</u>
```
Orthogroup      allMis_protein  anaPla_protein  anoCar_protein  bosTau_protein  bufBuf_protein  chrPic_protein      danRer_protein  galGal_protein  homSap_protein  musMus_protein  oryLat_protein  ranTem_protein      taeGut_protein  takRub_protein  xenTro_protein  Total
```

Based on the output generated above using `head -n 1`, we want to replace the original species name in the result files with our species code indicated in **table 1**. To do this, we will apply the `sed` command for substitution (will be shown later)

---
### Step 1. Copy the `Othrogroups.GeneCount.tsv` file
The Orthofinder results are saved outside of the shared repository, therefore the first step was to copy the `Othrogroups.GeneCount.tsv` file to our designated analysis directory located within the shared respository. In the process this newly copied file was renamed to `COPY_Orthogroups.GeneCount.tsv`.

```
 cp ~/btec_640/genomic_results/Orthogroups.GeneCount.tsv ~/btec_640/genomics_project/actinopterygii_group5/testing_genomics_project/analysis/COPY_Orthogroups.GeneCount.tsv
 ```

### Step 2. Change the column names in the `COPY_Orthogroups.GeneCount.tsv` to the designated species code using `sed`
The command `sed` replaces the species name in the first line of the `COPY_Orthogroups.GeneCount.tsv`.

```
PROT_SUFFIX="_protein"

sed -i "1s/${PROT_SUFFIX}//g" ${ANALYSISDIR}/COPY_Orthogroups.GeneCount.tsv
```
`s/${PROT_SUFFIX}` is a substitution command in sed that replaces the first occurrence of the pattern `${PROT_SUFFIX}` with nothing (designated as `//`) for every occurence as indicated with `g` (which means globally) in the first line of the file. The `-i` option tells sed to edit the file in place. The `1` before the `s` command specifies that the substitution should only be applied to the first line of the file.

### 3. Filtering the `COPY_Orthogroups.GeneCount.tsv` 

| Filter | Rule | Biological question | Next step |
| --- | --- | --- | --- |
| Single copy in all | every species = 1 | Which genes can we compare 1-to-1 across all species? | **Selection** |
| Lost in my class | my 3 species = 0, all others ≥ 1 | Which genes were potentially lost in my lineage? | **Gene losses** |


>[!IMPORTANT] Markdown report
> **Each member** should think about two workflows: (**NO CODING, JUST THINK ABOUT THE STRATEGY AND THE LOGIC YOU WOULD FOLLOW**)

> 1. How would you filter the the data to get only rows with single copy orthologs present in ALL the species.

> 2. How to filter data to get only rows with Orthogroups present in all the species except your group of interest. 

>Write down your name and the workflow in the markdown document (each member should do this).

#### Group Member Inputs
><u>Casey:</u> I would make a loop that goes through each row and looks for only cells with 15 total orthologs; it would be told to ignore any cells/rows with a number other than 15 total
> - Then, filter for cells/rows that are made up of only the number 1; ensuring that each total column is 15 because there are 15 species with only 1 ortholog each.
>
><u>Ivona:</u> I would go through each row and check that all 15 species would have a value of 1. Any rows containing a value other than 1 would be excluded, leaving only othrogroups with exactly one copy present in every species. To filter the data to only get rows with orthogroups present in all species expect my group of interest, I would go through each row and check that the three species of interest (*Danio rerio*, *Oryzias lapites*, and *Takifugu rubripes*) all have a value of 0, while the remaning 12 species have a value of at least 1. This would leave only orthogroups that are absent in all three fish species but present in every other.
>
><u>Ashleen:</u> To find single-copy orthologs present in all species, I would go through each row and check that all 15 species have exactly one gene present. Any rows with a 0 or more than 1 would be removed. For the second part, I would look for orthogroups where the three fish species (Danio rerio, Oryzias latipes, and Takifugu rubripes) have a value of 0, while the other 12 species each have at least one gene present. I would remove any rows that do not meet these conditions so that the final data only includes orthogroups missing from the three fish species but present in all the others.
>
><u>Sophie:</u> a)I would use a loop to cycle through all 15 species and have it ignore any row that isn't 1 to leave only the single-copy orthologs. b) I would further filter this to ensure that the three fish species are the only ones with a value of 0 and the remaining groups have at least one, ignoring the ones that don't.
>
><u>Noah:</u> For positive selection enrichment: 1. Read GeneCount table for rows with total of 15 orthologs. 2. Filter the remaining results so each species only has 1 ortholog copy. For gene loss: 1. Filter for orthologs that have 0 values in all three fish species. 2. Remove any orthologs that have a 0 for any other species. 


#### Step 3a. Filtering the `COPY_Orthogroups.GeneCount.tsv` file to identify orthogroups that are lost in actinopterygii

The awk command checks each row of the file and counts the number of columns that have a value of 0 (indicating that the orthogroup is lost in that species). If the count is equal to 3 (indicating that the orthogroup is lost in all three fish species), it prints the row to a new file called `putative_OG_lost_in_actinopterygii.tsv`.

```
Variable assignment for the species codes of Danio rerio, Oryzias latipes, and Takifugu rubripes.
SP1="danRer"
SP2="oryLat"
SP3="takRub"

Lost genes

awk -F'\t' -v s1="${SP1}" -v s2="${SP2}" -v s3="${SP3}" '
    NR==1 {for (COLUMN=2; COLUMN<NF; COLUMN++) {if ($COLUMN==s1) c1=COLUMN; if ($COLUMN==s2) c2=COLUMN; if ($COLUMN==s3) c3=COLUMN}
           print; next}
    {LOST=0; for (COLUMN=2; COLUMN<NF; COLUMN++) if ($COLUMN==0) LOST++}
    LOST==3 && $c1==0 && $c2==0 && $c3==0' \
    ${ANALYSISDIR}/COPY_Orthogroups.GeneCount.tsv > ${ANALYSISDIR}/putative_OG_lost_in_actinopterygii.tsv

```
<u>Some notes with the above command:</u>
<br>`-v s1/2/3="${SP1/2/3}"` tells awk to create variables `s1`, `s2`, and `s3` with the values of the species codes for *Danio rerio*, *Oryzias latipes*, and *Takifugu rubripes*.

The `NR==1` block is executed for the first row of the file (the header row) and finds the column numbers for the three species codes. The `LOST` variable counts the number of columns with a value of 0 (indicating that the orthogroup is lost in that species). The final condition checks if `LOST` is equal to 3 and if the values in the columns for the three species codes are all 0, indicating that the orthogroup is lost in all three fish species. If this condition is met, the row is printed to the output file.

#### Step 3b. Filtering the `COPY_Orthogroups.GeneCount.tsv` file to identify orthogroups that has a single copy in actinopterygii

The second awk command filters the `COPY_GeneCount_codes.tsv` file to identify orthogroups that have a single copy in all 15 species and saves the results to `putative_OG_single_copy_in_actinopterygii.tsv`.

```
awk -F'\t' 'NR==1 {print; next}
            {SINGLE=0; for (COLUMN=2; COLUMN<NF; COLUMN++) if ($COLUMN==1) SINGLE++}
            SINGLE==15' ${ANALYSISDIR}/COPY_Orthogroups.GeneCount.tsv > ${ANALYSISDIR}/putative_OG_single_copy_in_actinopterygii.tsv
```
<u>Some notes with the above command:</u>
<br>The `NR==1` block is executed for the first row of the file (the header row) and prints it to the output file. The `SINGLE` variable counts the number of columns with a value of 1 (indicating that the orthogroup has a single copy in that species). The final condition checks if `SINGLE` is equal to 15, indicating that the orthogroup has a single copy in all 15 species. If this condition is met, the row is printed to the output file.

---
#### Extra notes
`NR` is a built-in variable in `awk` that represents the row number.
`NF` is a built-in variable in `awk` that represents the number of columns in a row
`1$` is the value inside column 1
`$NF` is the value in the last column of the row
`-v` tells awk that you are going to give a variable

### Final Notes
```text
- Keep the original input files unchanged.
- Save processed files and results in the appropriate directories.
- Make sure CDS and protein identifiers match.
- Preserve the mapping table for renamed sequences.
- Record sequence counts for each processing stage.
- Explain the commands and their syntax when code is added.
- Wait for instructor approval before running OrthoFinder.
```