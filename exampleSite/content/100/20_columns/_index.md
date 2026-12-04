+++
title = '1.2 Columns'
weight = 2
+++

`multiHcolumn` places `column`s next to each other, top-aligned. Below 48 rem (a phone) they stack.
`multiHcolumnT` is the same; both names exist for historic reasons.

```
{{</* multiHcolumn */>}}
{{%/* column */%}} ... {{%/* /column */%}}
{{%/* column */%}} ... {{%/* /column */%}}
{{</* /multiHcolumn */>}}
```

{{< multiHcolumn >}}
{{% column %}}
### Left

A short text.
{{% /column %}}
{{% column %}}
### Middle

A longer text that runs over several lines, to show that the columns start at the same height and do not
stretch to each other's size.
{{% /column %}}
{{% column %}}
### Right

* one
* two
* three
{{% /column %}}
{{< /multiHcolumn >}}
