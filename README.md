## How does the stopping rule matter for the sex ratio?

1. Preference for male children doesn't affect the large-sample aggregate sex ratio if births are independent and the probability of a boy stays constant.

    Let there be $n$ families and let the stopping rule be that after the birth of a male child, the family stops procreating. Let $p$ be the probability a male child is born and $q = 1 - p$, with $0 < p < 1$.

    Below, we divide the expected number of boys by the expected number of children. This gives the aggregate male share in a large sample. The corresponding ratio of boys to girls is $p/q$. Giving each family equal weight when averaging its male share answers a different question.

    After 1 round:  $\frac{pn}{n} = p$

    After 2 rounds: $\frac{(pn + qpn)}{(n + qn)} = \frac{(p + pq)}{(1 + q)} = \frac{p(1 + q)}{(1 + q)}$

    After 3 rounds: $\frac{(pn + qpn + q^2pn)}{(n + qn + q^2n)}$
                    $= \frac{(p + pq + q^2p)}{(1 + q + q^2)}$


    After $k$ rounds: $\frac{np\sum_{j=0}^{k-1}q^j}{n\sum_{j=0}^{k-1}q^j} = p$

    After infinite rounds:

    Expected total male children $= pn + qpn + q^2pn + \ldots$
                        $= pn (1 + q + q^2 + \ldots)$
                        $= \frac{np}{(1 - q)}$

    Expected total children $= n + qn + q^2n + \ldots$
                   $= n (1 + q + q^2 + \ldots)$
                   $= \frac{n}{(1 - q)}$

    Prop. Male     $= \frac{np}{(1 - q)} * \frac{(1 - q)}{n}$
                   $= p$

    If it still seems like a counterintuitive result, here's one way to think about it. Of the $nq^{k-1}$ families expected to reach round $k$, a fraction $p$ are expected to have a boy. The same logic applies to other stopping rules based on earlier births. Forcing the next birth to be a boy changes that probability.

2. When families prefer male children but have similar preferences for family size, there is a strong negative correlation between the number of children and the proportion of male children.

3. The preference for male children and the within-family proportion of male children are weakly correlated if people have a preference of not having too many children. But if there is a preference for very large families, e.g., 15 children, the correlation can be non-negligible (though still small).

4. In the simulation where a preference for large families goes with a preference for male children, the correlation between preference for male children and the within-family proportion of male children is 0.084. Shuffling the same maximum family sizes across families gives 0.055.


### Script and Output

* [Script (Rmd)](prop_men.Rmd) and [Output (md)](prop_men.md)

Run `Rscript --vanilla check.R` with `rmarkdown` and Pandoc installed to rebuild the output and check the simulations against all possible sequences of five births.
