library(shiny)
library(shinydashboard)
library(tidyverse)
library(lubridate)
library(plotly)
library(DT)
library(scales)

campaign <- read_csv("marketing_campaign_data.csv") |>
  mutate(
    date = ymd(date),
    roas = revenue / spend,
    conversion_rate = conversions / clicks
  )

ui <- dashboardPage(
  dashboardHeader(title = "Campaign Explorer"),
  dashboardSidebar(
    dateRangeInput(
      inputId = "date_range",
      label = "Choose date range",
      start = min(campaign$date),
      end = max(campaign$date)
    ),
    selectInput(
      inputId = "channels",
      label = "Choose channels",
      choices = unique(campaign$channel),
      selected = unique(campaign$channel),
      multiple = TRUE
    ),
    selectInput(
      inputId = "metric",
      label = "Choose metric",
      choices = c("spend", "clicks", "conversions", "revenue", "roas"),
      selected = "revenue"
    )
  ),
  dashboardBody(
    fluidRow(
      valueBoxOutput("spend_box"),
      valueBoxOutput("revenue_box"),
      valueBoxOutput("roas_box")
    ),
    fluidRow(
      box(
        title = "Trend Over Time",
        width = 12,
        solidHeader = TRUE,
        status = "primary",
        plotlyOutput("trend_plot")
      )
    ),
    fluidRow(
      box(
        title = "Channel Summary",
        width = 12,
        solidHeader = TRUE,
        status = "info",
        DTOutput("summary_table")
      )
    )
  )
)

server <- function(input, output) {

  filtered_data <- reactive({
    req(input$date_range, input$channels)

    campaign |>
      filter(
        date >= input$date_range[1],
        date <= input$date_range[2],
        channel %in% input$channels
      )
  })

  channel_summary <- reactive({
    filtered_data() |>
      group_by(channel) |>
      summarize(
        spend = sum(spend),
        clicks = sum(clicks),
        conversions = sum(conversions),
        revenue = sum(revenue),
        roas = revenue / spend,
        conversion_rate = conversions / clicks,
        .groups = "drop"
      )
  })

  output$spend_box <- renderValueBox({
    valueBox(dollar(sum(filtered_data()$spend)), "Total Spend", icon = icon("dollar-sign"), color = "blue")
  })

  output$revenue_box <- renderValueBox({
    valueBox(dollar(sum(filtered_data()$revenue)), "Total Revenue", icon = icon("chart-line"), color = "green")
  })

  output$roas_box <- renderValueBox({
    valueBox(round(sum(filtered_data()$revenue) / sum(filtered_data()$spend), 2), "ROAS", icon = icon("bullseye"), color = "yellow")
  })

  output$trend_plot <- renderPlotly({
    plot_data <- filtered_data() |>
      group_by(date, channel) |>
      summarize(value = sum(.data[[input$metric]]), .groups = "drop")

    p <- ggplot(plot_data, aes(x = date, y = value, color = channel)) +
      geom_line(linewidth = 1) +
      labs(x = "Date", y = str_to_title(input$metric), color = "Channel") +
      theme_minimal()

    ggplotly(p)
  })

  output$summary_table <- renderDT({
    channel_summary() |>
      mutate(
        spend = dollar(spend),
        revenue = dollar(revenue),
        roas = round(roas, 2),
        conversion_rate = percent(conversion_rate, accuracy = 0.1)
      ) |>
      datatable(options = list(pageLength = 5))
  })
}

shinyApp(ui = ui, server = server)
