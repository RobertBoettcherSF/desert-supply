# Balance notes

Each `own` value in `data/*.csv` points to one note here (`B-<n>`). A note says why the value was chosen and what would replace it.

## B-001 Commonwealth stores per man and day
Placeholder: the German field ration weight (1,324 g, FM-E 101-10). To be replaced by a British or Commonwealth ration scale from a free source.

## B-002 Tank fuel per km
Proxy: 3 miles per US gallon, the truck-tractor rate in FM 101-10 (1941), giving 573 g per km. Real tank rates vary by type and terrain and still need a source.

## B-003 Ammunition per firing
Placeholders for the step-1 kernel: 600 kg per gun and 2 kg per man for one firing. They only exercise the ammunition draw; combat (step 4) will replace them with sourced figures per weapon class.

## B-004 Step-1 test scenario
Three hexes, three depots and two test formations with round numbers. These are not historical units or stocks; the scenario exists to run the kernel and its invariants.

## B-005 Stage lengths
A week in three operations stages of 2, 2 and 3 days, so the stages add up to exactly 7 days (Setup checks this). The design asks for stages of 2 to 3 days (docs/SYSTEM.md 1.2).

## B-006 Hex size
8 km per hex, Robert's decision of 2026-12-06.

## B-007 Weekly fuel and water loss in depots (sturdy containers)
Own assumption, no source: 3 % of the fuel and water held in a depot is lost each week to evaporation and spillage (about 0.4 % a day in desert heat). The same rate applies to both goods because both sit in the same kind of container. Wells and pipelines will be exempt once they exist. Status: tbd. Replace with a sourced rate if one turns up; the balance runs will test the effect of +/-20 % (docs/SYSTEM.md 8.3).

## B-008 Weekly loss in depots while flimsy tins are in use (Commonwealth)
Own value: 8 % a week, against 3 % for sturdy containers (B-007). Derivation: the direction is historical. PLAYFAIR-I p280 reports that the wastage from the flimsy 4-gallon containers was very high (Sollum, January 1941), and PLAYFAIR-III p91 reports an estimate that a supply convoy sometimes lost as much as 40 % of its petrol to leakage (December 1941). The 40 % is a worst case for one rough desert trip, not a weekly depot rate, so the depot rate is set to one fifth of it: 8 %. The Axis row repeats 3 %. Convoy and truck-line losses are a separate mechanism that arrives with the transport module and will use the 40 % as an upper bound. Status: tbd.

## B-009 Dates of the flimsy-tin period
Own dates: from 1940-06-10 (Italy declares war, the start of the desert war) to 1942-12-31 (the end of the span this design covers). The evidence is that the tins were still the main container in December 1941 (PLAYFAIR-III p91); no source found yet for when sturdy containers replaced them, so the period is not shortened below the scenario span. Status: tbd.
