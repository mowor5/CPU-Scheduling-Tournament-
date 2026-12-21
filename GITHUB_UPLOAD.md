# Putting this on GitHub

1. On github.com choose **New repository**, name it `cpu-scheduling-tournament`, and leave "Add a README" unticked.
2. Unzip the package, open a terminal inside the `cpu-scheduling-tournament` folder and run:

```
git init
git add .
git commit -m "Add CPU Scheduling Tournament"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/cpu-scheduling-tournament.git
git push -u origin main
```

Uploading through the website also works, but check that the hidden `.github` folder and `.gitignore` went up.

3. For a live demo: **Settings > Pages > Deploy from a branch**, pick `main` and `/docs`.
4. Suggested description: *FCFS vs SJF vs Round Robin CPU scheduling in 8086 Assembly (EMU8086)*. Topics: `assembly`, `8086`, `emu8086`, `cpu-scheduling`, `operating-systems`.
