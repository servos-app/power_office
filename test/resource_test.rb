require_relative "test_helper"

class PowerOffice::ResourceTest < Minitest::Test
  include PowerOfficeTestHelpers

  def setup
    super
    respond_with_token
  end

  def test_list_sends_paging_and_endpoint_filters_under_power_offices_names
    @connection.respond_with(body: '[{"Id":1}]')

    customers = client.customers.list(page_number: 2, page_size: 100, customerNos: "10000-10999")

    assert_equal [{"Id" => 1}], customers.data
    assert_request "GET", "#{API_URL}/Customers?PageNumber=2&PageSize=100&customerNos=10000-10999"
  end

  def test_list_is_empty_when_power_office_answers_204
    @connection.respond_with(status: 204, body: "")

    assert_equal [], client.customers.list.data
  end

  def test_each_reads_every_page_up_to_the_page_count_power_office_names
    pages = {"x-pagination" => ['{"totalPages":2}']}
    @connection.respond_with(body: '[{"Id":1},{"Id":2}]', headers: pages).respond_with(body: '[{"Id":3}]',
      headers: pages)

    assert_equal [1, 2, 3], client.customers.each(customerNos: "10000").map { |customer| customer["Id"] }
    first, second = @connection.api_requests
    assert_request "GET", "#{API_URL}/Customers?PageNumber=1&PageSize=1000&customerNos=10000", first
    assert_request "GET", "#{API_URL}/Customers?PageNumber=2&PageSize=1000&customerNos=10000", second
  end

  def test_each_stops_after_an_empty_204
    @connection.respond_with(status: 204, body: "")

    assert_equal [], client.customers.each.to_a
    assert_equal 1, @connection.api_requests.size
  end

  def test_sub_ledger_number_series_lists_the_clients_number_series
    @connection.respond_with(body: '[{"GeneralLedgerAccountNo":1500}]')

    assert_equal [{"GeneralLedgerAccountNo" => 1500}], client.sub_ledger_number_series.each.to_a
    assert_request "GET", "#{API_URL}/SubLedgerNumberSeries?PageNumber=1&PageSize=1000"
  end

  def test_list_without_paging_sends_no_query
    @connection.respond_with(body: "[]")

    assert_equal [], client.vat_codes.list.data
    assert_request "GET", "#{API_URL}/VatCodes"
  end
end
