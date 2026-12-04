+++
title = '2.2 Choice'
weight = 2
+++

Alternatives side by side with an "or" badge. The default word comes from the language of the site
(try the Dutch build). `{{</* or "and" */>}}` would use another word.

{{% choice %}}
```c
LEDS = 0x1;
```
{{% or %}}
```c
LEDS |= 1u << 0;
```
{{% /choice %}}
