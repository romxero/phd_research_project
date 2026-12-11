#!/usr/bin/env julia

# Theme-by-vote tests for r/Natalism comments in radmta/natalism.
#
# The reported model is a logistic regression of the two vote classes on theme,
# with standard errors clustered on the submission (link_id). A contingency
# table is printed with that model. A binomial mixed model with a random
# intercept for the submission is a sensitivity. Emotion, cluster, cosine
# similarity, depth percentiles, and a three-tier ordinal outcome are not fit.
#
#   julia stats.jl
#   julia stats.jl comments.csv
#
# The CSV needs columns score, link_id, and theme_id. With no argument the
# script reads those fields from documents WHERE kind = 'comment'.

using Pkg
Pkg.activate(@__DIR__)
Pkg.instantiate()

using HTTP
HTTP.set_default_connection_limit!(16)

using CSV
using CategoricalArrays
using DataFrames
using Distributions
using FreqTables
using GLM
using HypothesisTests
using LinearAlgebra
using MixedModels
using StatsBase
using Statistics
using SurrealdbWS

const SURREALDB_HOST = "localhost"
const SURREALDB_PORT = 65002
const SURREALDB_USER = "root"
const SURREALDB_PASS = "root"
const SURREALDB_NAMESPACE = "radmta"
const SURREALDB_DATABASE = "natalism"

const COMMENT_QUERY = """
SELECT score, link_id, theme_id
FROM documents
WHERE kind = 'comment' AND score IS NOT NONE;
"""


function surreal_rows(sql::AbstractString)
    db = SurrealdbWS.Surreal("ws://$(SURREALDB_HOST):$(SURREALDB_PORT)/rpc")
    SurrealdbWS.connect(db, timeout=30)
    try
        SurrealdbWS.signin(db, user=SURREALDB_USER, pass=SURREALDB_PASS)
        SurrealdbWS.use(db, namespace=SURREALDB_NAMESPACE, database=SURREALDB_DATABASE)
        result = SurrealdbWS.query(db, sql=sql)
        return statement_rows(result)
    finally
        SurrealdbWS.close(db)
    end
end


function statement_rows(result)
    statements = result isa AbstractVector ? result : [result]
    for statement in statements
        statement isa AbstractDict || continue
        status = get(statement, "status", get(statement, :status, nothing))
        if status == "ERR"
            detail = get(statement, "result", get(statement, :result, statement))
            error("SurrealDB rejected the comment query:\n$detail")
        end
        rows = get(statement, "result", get(statement, :result, nothing))
        rows isa AbstractVector && return rows
    end
    error("SurrealDB returned no comment rows")
end


function cell(row, key)
    if row isa AbstractDict
        haskey(row, key) && return row[key]
        haskey(row, Symbol(key)) && return row[Symbol(key)]
    end
    return nothing
end


function as_int(value)
    value === nothing && return nothing
    value isa Integer && return Int(value)
    value isa AbstractFloat && return Int(round(value))
    value isa AbstractString && return parse(Int, value)
    return nothing
end


function as_theme(value)
    value === nothing && return nothing
    value isa Missing && return nothing
    text = strip(string(value))
    isempty(text) && return nothing
    lower = lowercase(text)
    (lower == "none" || lower == "null" || lower == "unassigned") && return nothing
    return text
end


function as_thread(value)
    value === nothing && return nothing
    text = strip(string(value))
    isempty(text) && return nothing
    # A record link comes back as documents:t3_...; the cluster id is the fullname.
    startswith(text, "documents:") && return text[length("documents:") + 1:end]
    return text
end


function comments_from_rows(rows)::DataFrame
    scores = Int[]
    threads = String[]
    themes = Union{String, Missing}[]
    for row in rows
        score = as_int(cell(row, "score"))
        thread = as_thread(cell(row, "link_id"))
        score === nothing && continue
        thread === nothing && continue
        push!(scores, score)
        push!(threads, thread)
        theme = as_theme(cell(row, "theme_id"))
        push!(themes, theme === nothing ? missing : theme)
    end
    return DataFrame(score=scores, thread_id=threads, theme=themes)
end


function load_comments(path::Union{Nothing, AbstractString}=nothing)::DataFrame
    if path === nothing
        println("reading comments from $(SURREALDB_NAMESPACE)/$(SURREALDB_DATABASE) documents")
        return comments_from_rows(surreal_rows(COMMENT_QUERY))
    end
    isfile(path) || error("comment file not found: $path")
    raw = CSV.read(path, DataFrame)
    for required in ("score", "link_id", "theme_id")
        hasproperty(raw, Symbol(required)) || error("CSV is missing column $required")
    end
    rows = (
        Dict("score" => row.score, "link_id" => row.link_id, "theme_id" => row.theme_id)
        for row in eachrow(raw)
    )
    return comments_from_rows(rows)
end


# Score 2 or higher is taken up. Score 0 or lower is marked down. Score 1 is excluded.
function prepare_model_frame(comments::DataFrame)
    n_comments = nrow(comments)
    n_score_one = count(==(1), comments.score)
    assigned = .!ismissing.(comments.theme)
    n_unassigned = count(.!assigned)
    keep = (comments.score .!= 1) .& assigned
    model = comments[keep, [:score, :thread_id, :theme]]
    model.theme = String.(model.theme)
    model.is_high_value = model.score .>= 2
    model.vote_class = ifelse.(model.is_high_value, "upward", "downward")
    isempty(model) && error("no modeled comments: score 1 and unassigned themes were excluded")
    reference = modal_theme(model.theme)
    model.theme = categorical(model.theme)
    ordered = [reference; filter(!isequal(reference), levels(model.theme))]
    levels!(model.theme, ordered)
    model.vote_class = categorical(model.vote_class, levels=["downward", "upward"], ordered=true)
    model.thread_id = categorical(model.thread_id)
    return (
        frame = model,
        n_comments = n_comments,
        n_score_one = n_score_one,
        n_unassigned = n_unassigned,
        n_modeled = nrow(model),
        reference = reference,
    )
end


function modal_theme(themes::AbstractVector{<:AbstractString})
    counts = countmap(themes)
    isempty(counts) && error("no themes to model")
    ranked = sort(collect(counts), by=pair -> (-pair[2], pair[1]))
    return first(ranked)[1]
end


function contingency_report(model::DataFrame)
    table = freqtable(model, :theme, :vote_class)
    chi = ChisqTest(Matrix{Int}(table))
    stat, expected, residuals = adjusted_residuals(table)
    n = sum(table)
    smallest = min(size(table)...)
    cramers = sqrt(stat / (n * (smallest - 1)))
    println("\nContingency table of theme by vote class")
    println("This chi-squared test treats comments as independent. It is not the test of RQ1.")
    println(chi)
    println("Cramér's V: ", round(cramers, digits=4))
    residual_table = DataFrame(
        theme = String[],
        vote_class = String[],
        observed = Int[],
        expected = Float64[],
        adjusted_residual = Float64[],
    )
    row_names = string.(names(table, 1))
    col_names = string.(names(table, 2))
    observed = Matrix{Int}(table)
    for i in axes(observed, 1), j in axes(observed, 2)
        push!(residual_table, (
            row_names[i],
            col_names[j],
            observed[i, j],
            expected[i, j],
            residuals[i, j],
        ))
    end
    println("Adjusted standardized residuals. At this sample size a value past ±1.96 is not a second gate.")
    show(stdout, MIME("text/plain"), residual_table; allrows=true, allcols=true)
    println()
    return (; table, chi, cramers, residual_table)
end


function adjusted_residuals(table)
    observed = Matrix{Float64}(table)
    n = sum(observed)
    row_sums = sum(observed, dims=2)
    col_sums = sum(observed, dims=1)
    expected = (row_sums * col_sums) ./ n
    any(expected .<= 0) && error("a theme-by-vote cell has an expected count of 0")
    stat = sum((observed .- expected) .^ 2 ./ expected)
    scale = sqrt.(expected .* (1 .- row_sums ./ n) .* (1 .- col_sums ./ n))
    residuals = (observed .- expected) ./ scale
    return stat, expected, residuals
end


# Liang-Zeger covariance. The bread is the model information matrix.
# The meat sums the logit scores inside each submission. G/(G-1) is the finite-sample factor.
function cluster_robust_vcov(model, clusters)
    predictors = modelmatrix(model)
    residual = Float64.(response(model)) .- Float64.(predict(model))
    n, p = size(predictors)
    length(clusters) == n || error("cluster ids do not match the fitted rows")
    groups = Dict{eltype(clusters), Vector{Int}}()
    for (i, cluster) in enumerate(clusters)
        push!(get!(groups, cluster, Int[]), i)
    end
    meat = zeros(p, p)
    for idx in values(groups)
        score = vec(sum(residual[idx] .* predictors[idx, :], dims=1))
        meat += score * score'
    end
    g = length(groups)
    g > 1 || error("cluster-robust standard errors need more than one thread")
    bread = vcov(model)
    return (g / (g - 1)) * bread * meat * bread
end


function wald_joint(coefs::AbstractVector, covariance::AbstractMatrix)
    k = length(coefs)
    k > 1 || error("the joint theme test needs a reference theme and at least one other theme")
    contrast = hcat(zeros(k - 1), Matrix{Float64}(I, k - 1, k - 1))
    difference = contrast * coefs
    middle = Symmetric(contrast * covariance * contrast')
    values = eigvals(middle)
    df = k - 1
    if any(values .<= 1e-8) || any(!isfinite, difference)
        return (; statistic = NaN, df, p_value = NaN, defined = false)
    end
    statistic = dot(difference, middle \ difference)
    return (; statistic, df, p_value = ccdf(Chisq(df), statistic), defined = true)
end


function odds_ratio_table(model, covariance::AbstractMatrix)
    estimates = coef(model)
    standard_errors = sqrt.(diag(covariance))
    z = estimates ./ standard_errors
    p_values = 2 .* ccdf.(Normal(), abs.(z))
    return DataFrame(
        term = coefnames(model),
        odds_ratio = exp.(estimates),
        ci_lower = exp.(estimates .- 1.96 .* standard_errors),
        ci_upper = exp.(estimates .+ 1.96 .* standard_errors),
        p_value = p_values,
    )
end


function predicted_probabilities(model, reference::AbstractString)
    names = coefnames(model)
    estimates = coef(model)
    intercept = estimates[1]
    rows = DataFrame(theme=String[], probability=Float64[])
    push!(rows, (reference, logistic(intercept)))
    for (name, estimate) in zip(names[2:end], estimates[2:end])
        theme = startswith(name, "theme: ") ? name[length("theme: ") + 1:end] : name
        push!(rows, (theme, logistic(intercept + estimate)))
    end
    return rows
end


logistic(x::Real) = 1 / (1 + exp(-x))


function fit_clustered_logit(model::DataFrame, reference::AbstractString)
    fit = glm(@formula(is_high_value ~ theme), model, Binomial(), LogitLink())
    covariance = cluster_robust_vcov(fit, model.thread_id)
    joint = wald_joint(coef(fit), covariance)
    ratios = odds_ratio_table(fit, covariance)
    probabilities = predicted_probabilities(fit, reference)
    println("\nRQ1. Logistic regression of upward vote on theme")
    println("Reference theme: ", reference)
    println("Standard errors are clustered on link_id. The intercept row is the odds for that reference theme.")
    if joint.defined
        println("Joint Wald test of the theme coefficients: χ²($(joint.df)) = ",
            round(joint.statistic, digits=3), ", p = ", joint.p_value)
    else
        println("Joint Wald test of the theme coefficients is undefined. The cluster covariance is singular.")
    end
    show(stdout, MIME("text/plain"), ratios; allrows=true, allcols=true)
    println("\nPredicted probability of an upward vote")
    show(stdout, MIME("text/plain"), probabilities; allrows=true, allcols=true)
    println()
    return (; fit, covariance, joint, ratios, probabilities)
end


function fit_random_intercept(model::DataFrame)
    println("\nSensitivity. Binomial mixed model with a random intercept for the submission")
    println("This is the within-thread association. It does not replace the clustered logistic regression.")
    fit = MixedModels.fit(
        MixedModel,
        @formula(is_high_value ~ theme + (1 | thread_id)),
        model,
        Binomial(),
        LogitLink(),
    )
    estimates = coef(fit)
    standard_errors = stderror(fit)
    ratios = DataFrame(
        term = coefnames(fit),
        odds_ratio = exp.(estimates),
        ci_lower = exp.(estimates .- 1.96 .* standard_errors),
        ci_upper = exp.(estimates .+ 1.96 .* standard_errors),
    )
    println(fit)
    show(stdout, MIME("text/plain"), ratios; allrows=true, allcols=true)
    println()
    return (; fit, ratios)
end


function run_theme_vote_tests(comments::DataFrame)
    prepared = prepare_model_frame(comments)
    println("comments read: ", prepared.n_comments)
    println("excluded at score 1: ", prepared.n_score_one,
        " (", round(100 * prepared.n_score_one / prepared.n_comments, digits=1), "%)")
    println("unassigned theme, excluded: ", prepared.n_unassigned,
        " (", round(100 * prepared.n_unassigned / prepared.n_comments, digits=1), "%)")
    println("modeled comments: ", prepared.n_modeled)
    println("threads in the model: ", length(unique(prepared.frame.thread_id)))
    contingency_report(prepared.frame)
    fit_clustered_logit(prepared.frame, prepared.reference)
    fit_random_intercept(prepared.frame)
    return prepared
end


function main(args::Vector{String}=ARGS)
    length(args) <= 1 || error("usage: julia stats.jl [comments.csv]")
    path = isempty(args) ? nothing : args[1]
    comments = load_comments(path)
    nrow(comments) == 0 && error("no comments with a score and a link_id")
    run_theme_vote_tests(comments)
    return nothing
end


main()
