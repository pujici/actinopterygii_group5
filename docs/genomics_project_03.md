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
Enter code here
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
Enter code here
```

### Step 5: Keep the Longest CDS per Gene

Select the longest CDS for each gene so that each gene is represented by only one sequence.

```text
Enter code here
```

### Step 6: Rename the Sequences

Rename the sequences using the species code and a five-digit number, such as `homSap_00001`. Save a mapping table connecting the new identifiers to the original headers and gene or protein identifiers.

```text
Enter code here
```

### Step 7: Translate CDS into Proteins

Translate the filtered and renamed CDS sequences into protein sequences. Make sure the identifiers in the CDS and protein FASTA files match.

```text
Enter code here
```

### Step 8: Compare Sequence Statistics

Record the number of sequences at each stage to check that filtering and longest-isoform selection worked correctly.

```text
Enter code here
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
Enter code here
```

### Expected OrthoFinder Outputs

```text
- Orthogroups
- Gene trees
- Species tree
- Gene duplication events
- Comparative genomics statistics
```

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