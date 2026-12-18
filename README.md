# CPEE-CORRELATOR-SYNC

Correlator to synchronize process instances or parallel branches for the
cloud process execution engine (cpee.org), built with
[riddl](https://github.com/etm/riddl).

It exposes a single resource:

```
POST /
```

* `id` — string, identifies the synchronization point.
* `amount` — non-negative integer, how many callers have to arrive before
  all of them are released.

The first `amount - 1` callers are answered with a `CPEE-CALLBACK: true`
header, i.e. they wait. When the last caller arrives, all waiting callbacks
are invoked and the synchronization point is removed.

## Installation

* gem install cpee-correlator-sync

## Scaffold a local install

* cd ~/run
* cpee-correlator-sync new correlator-sync

## Running

```
./correlator-sync -v start
```

The port (default 9312) can be overridden on the command line:

```
./correlator-sync -o port=9312 -v start
```
