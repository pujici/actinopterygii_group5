### Genome Project: Part III

#### Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

#### Date: Oct 26, 2026

#### Version control through GitHub

#### How to Run: To run this script, save it as genomics_project_03.sh and execute it in your terminal using Bash.

#### Purpose: To prepare CDS and protein sequences from 15 vertebrate species for orthology analysis using OrthoFinder.

### Project Week 3 Deliverables**

```text
- Markdown report per activity
- Script in .sh extension, at least one per activity
- GitHub repository updates
- Sequence preparation and statistics
- OrthoFinder script submitted for instructor review
```

### Step 1: Understand OrthoFinder**

OrthoFinder compares protein sequences from different species to identify orthologous genes and study evolutionary relationships.

```text
Enter code here
```

### Step 2: Inspect the Original CDS Files**

Inspect the original CDS FASTA files to identify multiple isoforms, long headers, pseudogenes, partial CDS, and mismatched CDS and protein identifiers.

```text
Enter code here
```

### Step 3: Define the Species Codes**

Goal: assign a short code to each species so the sequence headers are consistent.

```text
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

### Step 4: Remove Pseudogenes and Partial CDS

Use `seqkit grep` to keep records containing `protein_id=` and exclude pseudogenes and partial CDS.

```text
seqkit grep -n -r -p "protein_id=" ${INPUTDIR}/${NAME}_cds.fna | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > "$ANALYSISDIR/${CODE}_complete.fna"

```

### Step 5: Keep the Longest CDS per Gene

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

### Step 6: Rename the Sequences

Rename the sequences using the species code and a five-digit number, such as `homSap_00001`. Save a mapping table connecting the new identifiers to the original headers and gene or protein identifiers.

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

### Step 7: Translate CDS into Proteins

Translate the filtered and renamed CDS sequences into protein sequences. Make sure the identifiers in the CDS and protein FASTA files match.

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

### Step 8: Compare Sequence Statistics

Record the number of sequences at each stage to check that filtering and longest-isoform selection worked correctly.

```text
seqkit stats -a "$ANALYSISDIR"/*_longest.fna > "$ANALYSISDIR/stats_longest.txt"

seqkit stats -a "$ORTHODIR"/*_protein.faa > "$ORTHODIR/stats_protein.txt"

```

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

### Step 9: Prepare Files for OrthoFinder

Organize the final protein FASTA files so each species has its own file. Check that the sequence headers and identifiers are consistent.

```text
Enter code here
```

### Step 10: Prepare the OrthoFinder Script

Create a separate script named `03_orthofinder.sh`. Submit the script for instructor review before running OrthoFinder. Open a GitHub Issue titled **OrthoFinder script ready for review** and tag the instructor.

```text

orthofinder -f "$ORTHODIR" -t "$THREADS" -a "$ANALYSIS_THREADS"

```

### Expected OrthoFinder Outputs

```text
- Orthogroups
- Gene trees
- Species tree
- Gene duplication events
- Comparative genomics statistics
```

### 1. Orthofinder Outputs

Explore the OrthoFinder reslts

We gave OrthoFinder 15 protein files. How many files did it give us back?


| Directory / file | What is inside? (your own words) | Number of files | Will we use it? For which step? |
| --- | --- | --- | --- |
| `Orthogroups/Orthogroups.tsv` | | | |
| `Orthogroups/Orthogroups.GeneCount.tsv` | | | |
| `Orthogroups/Orthogroups_SingleCopyOrthologues.txt` | | | |
| `Orthogroups/Orthogroups_UnassignedGenes.tsv` | | | |
| `Orthogroup_Sequences/` | | | |
| `Single_Copy_Orthologue_Sequences/` | | | |
| `Gene_Trees/` | | | |
| `Resolved_Gene_Trees/` | | | |
| `Species_Tree/` | | | |
| `Orthologues/` | | | |
| `Gene_Duplication_Events/` | | | |
| `Comparative_Genomics_Statistics/` | | | |
| `Phylogenetic_Hierarchical_Orthogroups/` (only in some versions) | This directory holds files that show where common ancestors have divergent genes based on nodes of the full phylogentic tree; lets you zoom into certain parts of genetic trees to better see gene duplication or gene loss | 13 | Yes |
| `WorkingDirectory/` | This directoty holds all of the intermediate files; or files that the computer is using to help it run the rest of the code and create trees and orthogroups | 270 | No |
| `Log.txt` and `Citation.txt` | This file tells the reader which file was used for the computational work it just processed; as well as tells the reader where to find Trees and Clusters; the Citation file tells you who and what to cite if you arepubliching work using this software | 0 | No |


Question: Answer these by looking at the files (write the command you used for each one):

What is the difference between Orthogroups.tsv and Orthogroups.GeneCount.tsv? 
‘Orthogroups.tsv’ lists the ID of each protein listed for each ortholog and ‘Orthogroups.GeneCount.tsv’ is a table that counts how many copies of each ortholog are found per species. ‘Orthogroups.GeneCount.tsv’ would be used to find how many copies each species has.


Which one would you use to find the gene names of an orthogroup, and which one to find how many copies each species has?

Pick one orthogroup from Orthogroups_SingleCopyOrthologues.txt: 
How many sequences does its file in Single_Copy_Orthologue_Sequences/ have? 
Why that number?


Pick one large orthogroup (e.g. OG0000000):
How many genes does it have?


Open Orthologues/. 
How is it organized? What would you open to find the mouse ortholog of a human gene?

Look at the gene names inside any file. 
Can you tell which gene homSap_00123 is? 

What file do you need to translate it back to a gene name?




Open Comparative_Genomics_Statistics/Statistics_Overall.tsv and Statistics_PerSpecies.tsv.


Table: Species Report


| Species | Number of genes | Number (%) of genes in Orthogroups | Number of unassigned genes | Number of genes in species-specific orthogroups |
| --- | --- | --- | --- |
| `homSap` | | | | |
| `musMus` | | | | |
| `bosTau` | | | | |
| `galGal` | | | | |
| `taeGut` | | | | |
| `anaPla` | | | | |
| `anoCar` | | | | |
| `allMis` | | | | |
| `chrPic` | | | | |
| `xenTro` | | | | |
| `ranTro` | | | | |
| `bufBuf` | | | | |
| `danRer` | | | | |
| `oryLat` | | | | |
| `takRub` | | | | |


> - What % of all genes was assigned to orthogroups? Is any species far below the others? Why could that happen?

> - How many orthogroups contain **all** species? How many are **single-copy** in all species?

> - Teleost fishes had an extra whole-genome duplication. How do you think this affects the number of single-copy orthogroups across our 15 species?

> - Compare the number of genes per species with the numbers from your Part III table (after keeping the longest CDS). Do they match? They must! If they don't, what went wrong?


### 2. Count, edit and filter the orthogroup table

!!! NOTE!!! NEW SCRIPT MADE FOR THIS PART!!! Calling it _04.sh

Look at the column names in :`Orthogroups.GeneCount.tsv` using `head -n 1`

- Replace the original species name in resut files with our species codes from before

- Use a loop: chane header names; can use the "sed" command for substitution



#### 3. Filter the table

| Filter | Rule | Biological question | Next step |
| --- | --- | --- | --- |
| Single copy in all | every species = 1 | Which genes can we compare 1-to-1 across all species? | **Selection** |
| Lost in my class | my 3 species = 0, all others ≥ 1 | Which genes were potentially lost in my lineage? | **Gene losses** |


>[!IMPORTANT] Markdown report
> **Each member** should think about two workflows: (**NO CODING, JUST THINK ABOUT THE STRATEGY AND THE LOGIC YOU WOULD FOLLOW**)

> 1. How would you filter the the data to get only rows with single copy orthologs present in ALL the species.

> 2. How to filter data to get only rows with Orthogroups present in all the species except your group of interest. 

>Write down your name and the workflow in the markdown document (each member should do this).

> Once everyone wrote their strategies, notify me before moving to the next step.

Casey: I would make a loop that goes through each row and looks for only cells with 15 total orthologs; it would be told to ignore any cells/rows with a number other than 15 total
    Then, filter for cells/rows that are made up of only the number 1; ensuring that each total column is 15 because there are 15 species with only 1 ortholog each.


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