Male Children
================
Gaurav
June 10, 2021

# Stopping Rule = 5 kids or if I have 1 male baby

``` r
set.seed(31415)

n_samples = 10^4
prop_male = rep(NA, n_samples)
n_kids = rep(0, n_samples)
max_kids = 5 # pref. for max family size
# stopping rule is if i have 1 male kid
n_male = rep(0, n_samples)

for (i in 1:n_samples){

    children = c()

    kids = 1
    while (kids <= max_kids){
        child = rbinom(1, 1, .5)
        children <- c(child, children)
        n_kids[i] = kids
        kids = kids + 1
        if (child == 1) {
            break
       }
    }
    prop_male[i] = mean(children)
    n_male[i] = sum(children)
}

total_male_kids = sum(prop_male*n_kids)
total_kids = sum(n_kids)
total_male_kids/total_kids
```

    ## [1] 0.5027745

``` r
cor(prop_male, n_kids)
```

    ## [1] -0.9309969

``` r
mean(prop_male)
```

    ## [1] 0.6897983

``` r
### Average family size with a girl vs. without one
has_girl = n_kids > n_male
mean(n_kids[has_girl])
```

    ## [1] 2.858458

``` r
mean(n_kids[!has_girl])
```

    ## [1] 1

# Stopping Rule = When I have 60% male kids or 3 kids

``` r
set.seed(31415)

n_samples = 10^6
prop_male = rep(NA, n_samples)
n_kids = rep(0, n_samples)
max_kids = 3
pref = .60

for (i in 1:n_samples){

    p = c()

    kids = 1
    while (kids <= max_kids){
        p <- c(p, rbinom(1, 1, .5))
        n_kids[i] = kids
        prop_male[i] = mean(p)
        if (prop_male[i] >= pref){
            break
        }
        kids = kids + 1
    }
}

total_male_kids = sum(prop_male*n_kids)
total_kids = sum(n_kids)
total_male_kids/total_kids
```

    ## [1] 0.5002648

``` r
mean(n_kids)
```

    ## [1] 2.00164

``` r
cor(prop_male, n_kids)
```

    ## [1] -0.8940004

``` r
# Only a first-born boy reaches 60% before the third birth.
stopifnot(all(n_kids %in% c(1, 3)), abs(mean(n_kids) - 2) < .005)
```

# Stopping Rule = When I have 10–70% male kids or 15 kids

``` r
set.seed(31415)

n_samples = 10^6
prop_male = rep(NA, n_samples)
n_kids = rep(0, n_samples)
max_kids = 15
pref = runif(n_samples, .1, .7)

for (i in 1:n_samples){

    p = c()

    kids = 1
    while (kids <= max_kids){
        p <- c(p, rbinom(1, 1, .5))
        n_kids[i] = kids
        prop_male[i] = mean(p)
        if (prop_male[i] >= pref[i]){
            break
        }
        kids = kids + 1
    }
}

total_male_kids = sum(prop_male*n_kids)
total_kids = sum(n_kids)
total_male_kids/total_kids
```

    ## [1] 0.4999013

``` r
cor(prop_male, pref)
```

    ## [1] 0.07677377

``` r
lm(prop_male ~ pref)
```

    ## 
    ## Call:
    ## lm(formula = prop_male ~ pref)
    ## 
    ## Coefficients:
    ## (Intercept)         pref  
    ##      0.6759       0.1270

# How does cor(pref, prop_male) vary by max_kids?

``` r
sim_male_kids <- function(max_kids, pref) {
    n_samples = length(pref)
    if (length(max_kids) == 1) max_kids = rep(max_kids, n_samples)
    stopifnot(length(max_kids) == n_samples)
    n_kids = n_male = numeric(n_samples)

    for (i in seq_len(n_samples)) {
        for (k in seq_len(max_kids[i])) {
            n_male[i] = n_male[i] + rbinom(1, 1, .5)
            n_kids[i] = k
            if (n_male[i]/k >= pref[i]) break
        }
    }
    data.frame(n_kids, n_male, prop_male = n_male/n_kids)
}

summarize_families <- function(families, pref) {
    with(families, data.frame(
        mean_male = sum(n_male)/sum(n_kids),
        cor_n_kids_prop_male = cor(n_kids, prop_male),
        cor_pref = cor(prop_male, pref),
        lm_pref_coef = unname(coef(lm(prop_male ~ pref))[2])
    ))
}

set.seed(31415)
n_samples = 10^6
pref = runif(n_samples, .1, .7)
res = do.call(rbind, lapply(3:10, function(max_kids) {
    families = sim_male_kids(max_kids, pref)
    data.frame(max_kids, summarize_families(families, pref))
}))
res
```

    ##   max_kids mean_male cor_n_kids_prop_male      cor_pref lm_pref_coef
    ## 1        3 0.4996022           -0.9292635 -0.0006330946 -0.001340316
    ## 2        4 0.5001548           -0.9115618  0.0111349699  0.021878703
    ## 3        5 0.4999639           -0.8767592  0.0211827395  0.039717607
    ## 4        6 0.5006418           -0.8421468  0.0302210382  0.054866310
    ## 5        7 0.4995152           -0.8093580  0.0417951803  0.074243055
    ## 6        8 0.4998686           -0.7799539  0.0482482691  0.084251025
    ## 7        9 0.5001601           -0.7533060  0.0534403994  0.092073273
    ## 8       10 0.5000473           -0.7295298  0.0594090846  0.101308938

# What Happens If We Vary Preference for Large Family With Preference for Male Kids?

``` r
set.seed(31415)

n_samples = 10^6
pref = runif(n_samples, .1, .7)
family_caps = as.integer(pref*20 + runif(n_samples, .4, 1)*4)
families = sim_male_kids(family_caps, pref)
summarize_families(families, pref)
```

    ##   mean_male cor_n_kids_prop_male   cor_pref lm_pref_coef
    ## 1  0.500096           -0.6270244 0.08407288    0.1425314

``` r
cor(family_caps, families$prop_male)
```

    ## [1] 0.08346871

What if we keep the same distribution of maximum family sizes but
shuffle them across families?

``` r
shuffled_caps = sample(family_caps)
shuffled = sim_male_kids(shuffled_caps, pref)
summarize_families(shuffled, pref)
```

    ##   mean_male cor_n_kids_prop_male cor_pref lm_pref_coef
    ## 1 0.4996976           -0.6536829 0.055098   0.09532388

## How can we get a different sex ratio with essentially the same mean within-family proportion?

I am going to simulate what happens if a family practices sex selection
after 3 or 4 girls. The family stops at the first boy or its maximum
family size, whichever comes first. If the family reaches the next birth
after that many girls, I assume that birth is a boy.

``` r
simulate_selection <- function(max_kids, first_boy, after_girls) {
    # Reaching the next birth requires both room for another child and no prior boy.
    selected = max_kids > after_girls & first_boy > after_girls
    n_kids = pmin(max_kids, first_boy, after_girls + 1L)
    n_male = as.integer(first_boy <= max_kids | selected)
    data.frame(n_kids, n_male, n_female = n_kids - n_male, selected)
}

selection_summary <- function(families) {
    with(families, data.frame(
        sex_ratio = sum(n_male)/sum(n_female),
        cor_n_kids_n_male = cor(n_male, n_kids),
        cor_n_kids_prop_male = cor(n_male/n_kids, n_kids),
        mean_family_proportion = mean(n_male/n_kids),
        fraction_reaching_selection = mean(selected)
    ))
}
```

``` r
set.seed(31415)
n_samples = 10^6
max_kids = sample.int(5, n_samples, replace = TRUE)
# With fair, independent births, rgeom counts girls before the first boy.
first_boy = 1L + rgeom(n_samples, .5)
no_selection = simulate_selection(max_kids, first_boy, Inf)
after_three = simulate_selection(max_kids, first_boy, 3)
after_four = simulate_selection(max_kids, first_boy, 4)
rbind(no_selection = selection_summary(no_selection),
      after_three = selection_summary(after_three),
      after_four = selection_summary(after_four))
```

    ##              sex_ratio cor_n_kids_n_male cor_n_kids_prop_male
    ## no_selection 0.9998141       -0.12471048           -0.5942787
    ## after_three  1.0646389        0.01468679           -0.5773262
    ## after_four   1.0154065       -0.06619881           -0.5850046
    ##              mean_family_proportion fraction_reaching_selection
    ## no_selection              0.6328606                    0.000000
    ## after_three               0.6379011                    0.050299
    ## after_four                0.6341092                    0.012437

Let’s also do a bootstrap s.e. of the sex ratio for the first 500
families in the four-girl scenario. Each draw keeps a family’s boys and
girls together.

``` r
ratio_se <- function(families, draws = 20000) {
    n = nrow(families)
    sd(replicate(draws, {
        i = sample.int(n, n, replace = TRUE)
        girls = sum(families$n_female[i])
        if (girls == 0) stop("Sex ratio undefined in a draw with no girls.")
        sum(families$n_male[i])/girls
    }))
}

set.seed(31415)
sample_500 = head(after_four, 500)
with(sample_500, sum(n_male)/sum(n_female))
```

    ## [1] 0.8893905

``` r
ratio_se(sample_500)
```

    ## [1] 0.05777126

How much does the ratio vary across all 2,000 nonoverlapping samples of
500 families in the same simulation?

``` r
boys = colSums(matrix(after_four$n_male, nrow = 500))
girls = colSums(matrix(after_four$n_female, nrow = 500))
sd(boys/girls)
```

    ## [1] 0.07055949
