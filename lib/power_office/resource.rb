module PowerOffice
  # Filters are endpoint-specific and passed through under PowerOffice's own
  # names (`customerNos:`, `lastChangedDateTimeOffsetGreaterThan:`).
  class Resource
    PAGE_SIZE = 1000

    attr_reader :client

    def initialize(client)
      @client = client
    end

    def list(page_number: nil, page_size: nil, **filters)
      get_page(resource_path, page_number: page_number, page_size: page_size, **filters)
    end

    # Every record on every page. PowerOffice refuses a page past the last
    # with a 400 and may answer a page with fewer records than asked for, so
    # the X-Pagination header's page count says when to stop.
    def each(**filters, &block)
      return enum_for(:each, **filters) unless block

      (1..).each do |page_number|
        response = list(page_number: page_number, page_size: PAGE_SIZE, **filters)
        response.data.each(&block)
        break if page_number >= response.total_pages
      end
    end

    protected

    def resource_path
      raise NotImplementedError, "Subclass must implement #resource_path"
    end

    def get_page(path, page_number: nil, page_size: nil, **filters)
      client.get(path, params: {PageNumber: page_number, PageSize: page_size, **filters}.compact)
    end
  end
end
