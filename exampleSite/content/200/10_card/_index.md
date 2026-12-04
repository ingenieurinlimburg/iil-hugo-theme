+++
title = '2.1 Card'
weight = 1
+++

```
{{%/* card title="Needs" icon="toolbox" */%}} ... {{%/* /card */%}}
```

Inside columns the cards have the same height:

{{< multiHcolumn >}}
{{% column %}}
{{% card title="You need" icon="toolbox" %}}
* a board
* a USB cable
{{% /card %}}
{{% /column %}}
{{% column %}}
{{% card title="You learn" icon="graduation-cap" %}}
How to blink an LED from a program that you compile yourself, which takes a little longer to explain.
{{% /card %}}
{{% /column %}}
{{% column %}}
{{% card title="Without icon" %}}
The icon is optional.
{{% /card %}}
{{% /column %}}
{{< /multiHcolumn >}}
