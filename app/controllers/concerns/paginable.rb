module Paginable
  def paginate(scope)
    page = params[:page].to_i
    page = 1 if page <= 0

    per_page = params[:per_page].to_i
    per_page = 20 if per_page <= 0
    per_page = 100 if per_page > 100

    total_count = scope.count
    total_pages = (total_count / per_page.to_f).ceil

    records = scope.offset((page - 1) * per_page).limit(per_page)

    {
      records: records,
      page: page,
      per_page: per_page,
      total_pages: total_pages,
      total_count: total_count
    }
  end

  def paginate_response(paginated, key_name:)
    key = (key_name.is_a?(Symbol) ? key_name : key_name.to_sym)
    {
        key => paginated[:records],
        pagination: {
          page: paginated[:page],
          per_page: paginated[:per_page],
          total_pages: paginated[:total_pages],
          total_count: paginated[:total_count]
        }
      }
  end
end
