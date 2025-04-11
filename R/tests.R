
# talvez apagar estas funções? 

# test_colname <- function(search_list, col_name) {
#   col_names <- search_list |> names()
#   col_name %in% col_names
# }
#
# test_col_exists <- function(search_list, col_name){
#   is.null( search_list[[col_name]] )
# }

#' test if item in gtrend/search_item is empty
#' @noRd
is_item_empty <- function(search_list, item_name) {
  length( search_list[[item_name]] ) < 1
}

