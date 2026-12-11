# Verifiable Prototype

> Stub - to be filled in after architecture is designed.

Building incrementally. Each step has a checkpoint with verification criteria.

## Proposed Steps

### Step 1: Document current behavior with test commands
Verify each output mode works as documented.

**Checkpoint 1:**
- [ ] `--raw` outputs exact API response
- [ ] Code intent outputs extracted code
- [ ] Non-TTY output is plain text without prefix

### Step 2: Identify gaps in "unopinionated" output
Compare actual output to ideal output for pipe use cases.

**Checkpoint 2:**
- [ ] Gap analysis documented
- [ ] Specific recommendations listed

### Step 3: Propose minimal changes (if needed)
Document what changes would close the gaps.

**Checkpoint 3:**
- [ ] Changes are minimal and surgical
- [ ] Backwards compatibility preserved
