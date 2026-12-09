module PowerOffice
  module Resources
    # The client's number series for customers, suppliers and employees. Go
    # posts the lines of each series to its general ledger account, such as
    # 1500 for customers.
    #
    # @see https://developer.poweroffice.net/endpoints/clients-settings/accounting-settings
    class SubLedgerNumberSeries < Resource
      protected

      def resource_path
        "/SubLedgerNumberSeries"
      end
    end
  end
end
