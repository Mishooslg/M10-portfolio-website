# M10 Portfolio Website

This folder contains a Quarto website for the assignment "Hands-on Practice on Sharing Outputs with the Audience."

## Main files

- `_quarto.yml`: website settings and navigation
- `index.qmd`: home page
- `dashboard.qmd`: static dashboard page
- `shiny-app.qmd`: Shiny app page
- `shinylive.qmd`: essay on Shinylive
- `data/marketing_campaign_data.csv`: campaign dataset
- `app.R`: Shiny app code from the previous dashboard assignment

## How to render locally

Open this folder as an RStudio project. Then click **Render Website** in the Build tab.

Or run this in the Terminal:

```bash
quarto render
```

## How to publish to GitHub Pages

1. Create a GitHub repo.
2. Upload/push all files in this folder.
3. Run `quarto render` so the `docs` folder is created.
4. In GitHub, go to Settings > Pages.
5. Choose `main` branch and `/docs` folder.
6. Copy the public website URL.

## Shiny app URL

https://msolgi.shinyapps.io/msdm-project/
