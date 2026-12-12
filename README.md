# FIFO

Depth is 2**AW (AW >= 2). Read data is valid while empty is low.
Transfers use flags sampled before the rising edge. A full queue rejects
a push even on a simultaneous pop. Sync reset is synchronous.

Assert the common async FIFO reset at startup. Release is synchronized locally.
Full stays high through write reset. Remote flags can be conservative.
Before physical implementation constrain Gray bus skew and source-to-first-stage
delay to fit the faster clock period. Review synchronizer placement and CDC reports.
RTL simulation cannot model analog metastability.

## Windows x64

Use Python 3.11+ and Git. Run from this repository.

    python setup.py
    python run.py
    python run.py sync_fifo --wave
    python run.py async_fifo --wave

Add --xc7 for Xilinx 7-series mapping. Logs and VCD files are in build/.
