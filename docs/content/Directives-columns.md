---
title: "Directives: columns"
description: "Directives: columns"
---

# Directives: columns

Abbreviation: `col`.

`{columns:` _ncol_ `}`

This directives specifies that the remainder of the song must be
printed in _ncol_ columns.

Example:

    {columns: 2}
    {col: 2}

## CAVEAT

Some images produced by delegates, e.g. ABC, are produced based on the
value of columns at the **end** of the song. If your images come out too
small, you may try adding a `{columns:1}` at the end of your song.

See also: [column_break]({{< relref "Directives-column_break" >}}).

See also: [settings.columns]({{< relref "ChordPro-Configuration-Generic#columns" >}}).
