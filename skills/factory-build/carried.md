# Carried by factory-run

When the factory-run skill says it **carries** the item, it owns the stops and names the code branch. Then:

- **Start**: the proposal is merged, so the plan on the default branch is accepted. Create the code branch from the default branch and build there, from step 1.
- **Step 3**: open no pull request, set no state and write no issue comment. Hand back the verifier's verdict, the departures, and the build, test and lint output: factory-run opens the code pull request.
