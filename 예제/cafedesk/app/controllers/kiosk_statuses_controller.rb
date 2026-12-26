class KioskStatusesController < ApplicationController
  def show
    @status = KioskClient.new.status
  end
end
