# Results

Verification ROMs can report an ASCII serial verdict and/or a completed display. Read the manifest and individual test guide: a serial timing pass is insufficient for tests that also measure visible sprite pixels. A mismatched measured profile is a failure; an uncharacterized hardware revision is unknown. A timeout is not a pass. Measurement cartridges report raw results and calibration diagnostics, not an acceptance verdict.

New tests should document a stable terminal result and a bounded expected runtime, using serial reporting wherever practical. Existing protocols are retained to preserve reproducible ROM behavior. Hardware evidence and generated expected screens are distinguished in each experiment guide.
