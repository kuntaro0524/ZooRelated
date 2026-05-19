#!/bin/bash

sacct -j $1 --format=JobID,State,Elapsed,AllocCPUS,TotalCPU,MaxRSS
