# License Plate Recognition and PCB Component Detection (MATLAB)

Classical image-processing project in MATLAB, without deep learning. It has two goals:

1. **Read license plates** (English-style and Iranian plates) using segmentation and template matching
2. **Find ICs on a PCB photo** using sliding-window correlation

Developed as a computer assignment for the *Signals and Systems* course at the University of Tehran. In the English-plate part, the core image-processing steps (grayscale, thresholding, noise removal, connected-component labeling) are implemented **from scratch**, without built-in functions.

## Overview

| Script | Task | Main idea |
|---|---|---|
| `p1.m` | English-style plate recognition | Custom functions for every step, then template matching |
| `p2.m` | Iranian plate recognition (cropped plate image) | Same pipeline with built-in functions (`imbinarize`, `bwareaopen`, `bwlabel`) |
| `p3.m` | Iranian plate recognition (full car photo) | Locate the plate through the blue strip on its left side, crop it, then recognize |
| `p4.m` | IC detection on a PCB | Normalized correlation with the template and its 180-degree rotation |

## How It Works

### Plate recognition (`p1.m`, `p2.m`)

1. Load the image and resize it to 300 x 500
2. Convert to grayscale and binarize with an Otsu threshold (`graythresh`); invert so characters become white
3. **Noise removal:** remove connected components smaller than a given size
4. **Plate-frame removal:** find the very large component (the plate border) and subtract it
5. **Segmentation:** label connected components and sort them in reading order
6. **Recognition:** resize each character to 42 x 24 and compare it with the character templates using 2D correlation (`corr2`); the best match above 0.45 is accepted
7. Print the plate and save it to a text file (`p1_plate.txt`, `p2_plate.txt`, `p3_plate.txt`)

Letters are represented by the first character of their template file name (for example, the Persian letter م appears as `M`).

### Plate localization (`p3.m`)

Iranian plates have a blue strip on the left. The script converts the image to HSV, builds a blue-color mask, finds the column with the most blue pixels, estimates the plate height from the blue region, and crops a box whose width is 5 times its height. The crop is then passed through the recognition pipeline.

### IC detection on a PCB (`p4.m`)

1. Binarize the IC template and the PCB image
2. Create a 180-degree rotated copy of the template, since some ICs are mounted upside down
3. Slide the template across the PCB and compute a normalized correlation at every position (`correlation.m`)
4. Keep only the strongest match in each column, which localizes the IC much more precisely than a global threshold
5. Accept matches above 0.99, draw a blue rectangle around each, and suppress the neighborhood to avoid duplicate detections

## Custom Functions (from scratch)

| File | Purpose |
|---|---|
| `mygrayfun.m` | RGB to grayscale using a weighted sum of channels |
| `mybinaryfun.m` | Threshold-based binarization |
| `myremoveobject.m` | Remove small connected components using BFS flood fill (4-connectivity) |
| `mysegmentation.m` | Connected-component labeling with BFS, then sorting by rightmost column |
| `correlation.m` | Normalized correlation between two image patches |

## Results

- `p1.m` reads the sample English-style plate correctly (`DL5CH8855`).
- `p2.m` reads a sample Iranian plate correctly (`27M13322`).
- `p4.m` finds the three target ICs in the sample PCB image and marks them with rectangles. See the output figure in the report.

## Known Limitations

- Fixed thresholds (0.45 for characters, 0.99 for ICs) were tuned on the sample images and may need adjustment for other lighting conditions.
- Template matching is sensitive to noise and character shape. For example, `p3.m` on one sample plate returns an extra spurious character.
- Plate localization in `p3.m` assumes the blue strip is visible and the plate is roughly frontal.
- `p4.m` uses nested loops over every pixel position, so it is slow on large images.

## Requirements

- MATLAB with the **Image Processing Toolbox** (`imresize`, `imbinarize`, `graythresh`, `bwareaopen`, `bwlabel`, `corr2`, `rgb2hsv`, `imcrop`)

## Run

Run any script from MATLAB (for example `p1`). Each one opens a file chooser. Select a plate image for `p1`/`p2`/`p3`, or an IC image followed by a PCB image for `p4`.

The character templates are already saved as `english_train_set.mat` and `persion_train_set.mat`. To rebuild them from the template folders, run `english_mapset.m` or `persion_mapset.m`. These two scripts use Windows-style paths (`\`), so replace them with `filesep` on macOS or Linux.

## Repository Structure

```
.
├── p1.m, p2.m, p3.m, p4.m
├── mygrayfun.m, mybinaryfun.m, myremoveobject.m, mysegmentation.m, correlation.m
├── english_mapset.m, persion_mapset.m
├── english_train_set.mat, persion_train_set.mat
├── P1_Map Set/            # English character templates
├── Map set Farsi/         # Persian character templates
├── PCB/                   # IC template and PCB image
├── images/                # sample plate images
├── report.pdf             # report with code explanation and output (in Persian)
└── README.md
```

## Tools

MATLAB, Image Processing Toolbox

## Author

Abolfazl Baratzade, University of Tehran
