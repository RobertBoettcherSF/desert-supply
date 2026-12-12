# Sources

Every `hist` value in `data/*.csv` names one key below plus a page or paragraph (`KEY:p123`, `KEY:par85`). Only facts and numbers are taken; no text is copied. Licence status checked on 2026-12-06.

| Key | Work | Licence | Used for |
| --- | --- | --- | --- |
| `PLAYFAIR-I` | I. S. O. Playfair et al., *The Mediterranean and Middle East*, Vol. I (HMSO, London 1954), History of the Second World War, UK Military Series | UK Crown copyright, 50 years from publication, expired 2004 (Wikisource lists the pre-1976 volumes as out of copyright); scan from the original 1954 edition, not a modern reprint | water: half a gallon per man and one gallon per radiator per day (p. 263); wastage from flimsy 4-gallon containers very high (p. 280, direction only, B-008) |
| `PLAYFAIR-III` | I. S. O. Playfair et al., *The Mediterranean and Middle East*, Vol. III (HMSO, London 1960) | UK Crown copyright, 50 years from publication, expired 2010; original edition only | estimate that a supply convoy lost as much as 40 % of its petrol to leakage from flimsy 4-gallon tins, Dec 1941 (p. 91); used as a bound in docs/BALANCE.md B-008, not as a data value |
| `FME-101-10` | War Department, FM-E 101-10, *Staff Officers' Field Manual: Enemy Forces, Organization, Technical, and Logistical Data* (1 Oct 1942) | US federal work, public domain (17 U.S.C. 105); Internet Archive item `FM-E101-10`, Public Domain Mark | German field ration weight per man and day (par. 44b, p. 55) |
| `FM101-10-1941` | War Department, FM 101-10, *Staff Officers' Field Manual: Organization, Technical, and Logistical Data* (15 Jun 1941) | US federal work, public domain; Internet Archive item `FM101-10` | motor fuel per vehicle-mile for large formations (par. 85) and weight of gasoline per gallon (par. 262) |

## Other value kinds

- `own`: our own design value, with a derivation in `docs/BALANCE.md` (`B-<n>`). No other source kind exists: the loader refuses any other `source`.

## Unit conversions used

- 1 imperial gallon of water = 4.546 kg; half a gallon = 2.273 kg.
- 1 lb = 453.59 g; 2.92 lb = 1,324 g.
- 1 US gallon of gasoline = 6.1 lb = 2,767 g (FM 101-10 par. 262); 10 miles = 16.09 km, so 2,767 g / 16.09 km = 172 g per vehicle-km.
