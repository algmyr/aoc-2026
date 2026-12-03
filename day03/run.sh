#!/bin/bash
gcc $(gnustep-config --objc-flags) -std=gnu17 main.m $(gnustep-config --base-libs) -O3 -o main || exit 1
./main
