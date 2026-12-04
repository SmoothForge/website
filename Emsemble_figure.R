library(ggplot2)

set.seed(42)

# Forecast settings
n <- 50                         # Number of ensemble members
h <- seq(0, 72, by = 0.5)        # Three days, half-hourly resolution
hod <- h %% 24                   # Hour of the day

# Typical winter weekday electricity demand profile (GW)
hours <- c(0, 2, 4, 6, 8, 9, 12, 14, 16, 17.5, 19, 21, 24)
loads <- c(28, 24, 23, 27, 37, 39, 37, 36, 39, 43, 40, 34, 28)

# Smooth cyclic interpolation of the daily profile
profile <- splinefun(hours, loads, method = "periodic")

# Expected demand, with some variation between days
mu <- profile(hod) + 0.025 * h

# Forecast uncertainty (standard deviation in GW)
sigma <- 0.4 + 2.8 * (h / max(h))^0.8

# Simulate temporally correlated ensemble members
rho <- 0.9

sim <- replicate(n, {
  e <- arima.sim(
    model = list(ar = rho),
    n = length(h),
    sd = sqrt(1 - rho^2)
  )

  mu + sigma * as.numeric(e)
})

# Prepare data for plotting
dat <- data.frame(
  hour = rep(h, n),
  load = as.vector(sim),
  member = factor(rep(seq_len(n), each = length(h)))
)

# Plot ensemble forecast
p <- ggplot(dat, aes(hour, load, group = member)) +
  geom_line(
    colour = "#80ffbb",
    alpha = 0.18,
    linewidth = 0.5
  ) +
  scale_x_continuous(
    breaks = seq(0, 72, by = 12),
    expand = expansion(mult = 0.01)
  ) +
  labs(
    x = "Forecast horizon (hours)",
    y = "Electricity demand (GW)"
  ) +
  theme_classic(base_size = 14, base_family = "sans") +
  theme(
    panel.background = element_blank(),
    plot.background = element_blank(),
    panel.grid.major.y = element_line(colour = "#52728d", linewidth = 0.4),
    axis.line = element_line(colour = "#52728d"),
    axis.ticks = element_line(colour = "#52728d"),
    axis.text = element_text(colour = "#bed6ff", size = 12),
    axis.title = element_text(colour = "#ffffff"),
    plot.margin = margin(6, 9, 5, 5)
  )

# Run from the project root to regenerate the homepage figure.
ggsave(
  filename = file.path("assets", "electricity-forecast.png"),
  plot = p,
  device = grDevices::png,
  width = 5.7,
  height = 3.4,
  dpi = 220,
  bg = "transparent",
  type = "cairo"
)

if (interactive()) {
  print(p)
}
