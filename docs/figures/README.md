# Report figures

These are vector figures created for the EcoBuy Task 1 project. Each SVG uses a 2560 × 1440 viewBox, so it remains sharp when scaled for a report or portfolio page. They use rounded cards, a restrained color system, explicit labels, and embedded text rather than raster screenshots.

| Figure | File | Use in the report |
|---|---|---|
| 1 | [architecture-overview.svg](architecture-overview.svg) | Section 2.3: explain the global static delivery path and the regional API/data path |
| 2 | [request-sequence.svg](request-sequence.svg) | Section 2.3 or Appendix A: explain cache miss, OAC, catalogue request, and mock-order request behavior |
| 3 | [delivery-timeline.svg](delivery-timeline.svg) | Section 2.4 or Appendix A: show the four-week delivery sequence and evidence gate |

The figures describe the proposed PoC design and plan. They do not prove that AWS resources have been deployed. Replace the planning timeline with actual dates/status only after work is completed. Add performance and cost charts only when measured data exists; no synthetic measurements are presented as AWS results.

## Export guidance

Insert the SVG directly in Word when supported. If the submission workflow requires a raster image, export at 2560 × 1440 or higher with a white background and inspect text at the final page size. Keep the SVG source in the repository as the editable master. Use a figure number, a concise descriptive caption, and a source note such as “Source: Author's own illustration.”
